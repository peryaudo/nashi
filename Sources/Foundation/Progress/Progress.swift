// SPDX-License-Identifier: Apache-2.0
// The class Progress and the protocol ProgressReporting, declared from
// https://developer.apple.com/documentation/foundation/progress,
// https://developer.apple.com/documentation/foundation/progressreporting and the pages of their
// members (docs/spec/Foundation/Progress.md). The selectors are those of the Objective-C side of
// the same pages. `init(totalUnitCount:)` and `init(totalUnitCount:parent:pendingUnitCount:)` are
// class methods of Objective-C (`progressWithTotalUnitCount:`,
// `progressWithTotalUnitCount:parent:pendingUnitCount:`), whose selectors an initializer cannot
// carry. The string types are in include/Foundation/NSProgress.h.

import ObjectiveC
import FoundationEssentials
import Dispatch
internal import NashiRuntime

@objc(NSProgress)
open class Progress: NSObject, @unchecked Sendable {
    // https://developer.apple.com/documentation/foundation/progress/fileoperationkind-swift.struct
    public typealias FileOperationKind = __NSProgressFileOperationKind

    public typealias PublishingHandler = @Sendable (Progress) -> Progress.UnpublishingHandler?

    public typealias UnpublishingHandler = @Sendable () -> Void

    private final class CurrentFrame: NSObject {
        let progress: Progress
        let pending: Int64
        let previous: CurrentFrame?
        var claimed = false

        init(_ progress: Progress, _ pending: Int64, _ previous: CurrentFrame?) {
            self.progress = progress
            self.pending = pending
            self.previous = previous
        }
    }

    private static let currentKey = "org.nashi.Foundation.Progress.current"
    private static var frame: CurrentFrame? {
        get { Thread.current.threadDictionary[currentKey] as? CurrentFrame }
        set { Thread.current.threadDictionary[currentKey] = newValue }
    }

    private static let treeLock = ThreadingMonitor(recursive: true)

    private var total: Int64 = 0
    private var completed: Int64 = 0
    private var partial: Double = 0
    private weak var parent: Progress?
    private var hasParent = false
    private var portion: Int64 = 0
    private var credited = false
    private var children: [Progress] = []
    private var info: [ProgressUserInfoKey: Any] = [:]
    private var descriptionOverride: String?
    private var additionalOverride: String?

    public override init() {
        super.init()
    }

    @objc(initWithParent:userInfo:)
    public init(parent parentProgressOrNil: Progress?, userInfo userInfoOrNil: [ProgressUserInfoKey: Any]? = nil) {
        info = userInfoOrNil?.mapValues(Self.bridgedInfoValue) ?? [:]
        super.init()
        if let parent = parentProgressOrNil {
            precondition(Self.current() === parent)
            if let frame = Self.frame, !frame.claimed {
                frame.claimed = true
                parent.addChild(self, withPendingUnitCount: frame.pending)
            }
        }
    }

    public convenience init(totalUnitCount unitCount: Int64) {
        self.init(parent: Self.current())
        totalUnitCount = unitCount
    }

    public convenience init(totalUnitCount unitCount: Int64, parent: Progress, pendingUnitCount portionOfParentTotalUnitCount: Int64) {
        self.init()
        totalUnitCount = unitCount
        parent.addChild(self, withPendingUnitCount: portionOfParentTotalUnitCount)
    }

    @objc(discreteProgressWithTotalUnitCount:)
    open class func discreteProgress(totalUnitCount unitCount: Int64) -> Progress {
        let progress = Progress()
        progress.totalUnitCount = unitCount
        return progress
    }

    @available(*, noasync)
    @objc(currentProgress)
    open class func current() -> Progress? {
        frame?.progress
    }

    @available(*, noasync)
    @objc(becomeCurrentWithPendingUnitCount:)
    open func becomeCurrent(withPendingUnitCount unitCount: Int64) {
        precondition(Self.frame?.progress !== self)
        Self.frame = CurrentFrame(self, unitCount, Self.frame)
    }

    @available(*, noasync)
    @objc(resignCurrent)
    open func resignCurrent() {
        guard let frame = Self.frame, frame.progress === self else {
            preconditionFailure("Progress is not current")
        }
        Self.frame = frame.previous
        if !frame.claimed {
            Self.treeLock.held { completedUnitCount += frame.pending }
        }
    }

    @objc(addChild:withPendingUnitCount:)
    open func addChild(_ child: Progress, withPendingUnitCount inUnitCount: Int64) {
        Self.treeLock.lock()
        defer { Self.treeLock.unlock() }
        precondition(!child.hasParent)
        var ancestor: Progress? = self
        while let node = ancestor {
            if node === child { return }
            ancestor = node.parent
        }
        child.hasParent = true
        child.parent = self
        child.portion = inUnitCount
        children.append(child)
        childChanged(child, previous: 0)
        if isCancelled { child.cancel() }
        if isPaused { child.pause() }
    }

    public func performAsCurrent<ReturnType>(withPendingUnitCount unitCount: Int64, using work: () throws -> ReturnType) rethrows -> ReturnType {
        becomeCurrent(withPendingUnitCount: unitCount)
        defer { resignCurrent() }
        return try work()
    }

    private func notify(_ keys: [String], _ change: () -> Void) {
        for key in keys { willChangeValue(forKey: key) }
        change()
        for key in keys.reversed() { didChangeValue(forKey: key) }
    }

    private static let descriptionKeys = ["localizedDescription", "localizedAdditionalDescription"]

    private func updateCounts(total newTotal: Int64, completed newCompleted: Int64, partial newPartial: Double) {
        let oldFraction = fractionCompleted
        let oldFinished = isFinished
        let oldIndeterminate = isIndeterminate
        let newIndeterminate = newTotal < 0 || newCompleted < 0 || (newTotal == 0 && newCompleted == 0)
        let newFraction = Self.fraction(total: newTotal, completed: newCompleted, partial: newPartial)
        let newFinished = !newIndeterminate && newCompleted >= newTotal
        var keys: [String] = []
        if oldFraction != newFraction { keys += ["fractionCompleted"] + Self.descriptionKeys }
        if total != newTotal { keys += ["totalUnitCount"] + Self.descriptionKeys }
        if completed != newCompleted { keys += ["completedUnitCount"] + Self.descriptionKeys }
        if oldFinished != newFinished { keys.append("finished") }
        if oldIndeterminate != newIndeterminate { keys.append("indeterminate") }
        notify(keys) {
            total = newTotal
            completed = newCompleted
            partial = newPartial
        }
        if oldFraction != newFraction || oldFinished != newFinished {
            parent?.childChanged(self, previous: oldFraction)
        }
    }

    private func childChanged(_ child: Progress, previous: Double) {
        let portion = Double(child.portion)
        let oldContribution = max(0, min(previous, 1) * portion)
        let newContribution = max(0, min(child.fractionCompleted, 1) * portion)
        var nextPartial = partial + newContribution - oldContribution
        var nextCompleted = completed
        if child.isFinished && !child.credited {
            child.credited = true
            nextCompleted += child.portion
            nextPartial -= newContribution
            children.removeAll { $0 === child }
        }
        updateCounts(total: total, completed: nextCompleted, partial: nextPartial)
    }

    @objc(totalUnitCount)
    open var totalUnitCount: Int64 {
        get { Self.treeLock.held { total } }
        set { Self.treeLock.held { updateCounts(total: newValue, completed: completed, partial: partial) } }
    }

    @objc(completedUnitCount)
    open var completedUnitCount: Int64 {
        get { Self.treeLock.held { completed } }
        set { Self.treeLock.held { updateCounts(total: total, completed: newValue, partial: partial) } }
    }

    @objc(localizedDescription)
    open var localizedDescription: String! {
        get {
            Self.treeLock.lock()
            defer { Self.treeLock.unlock() }
            if let descriptionOverride { return descriptionOverride }
            if kind == .file {
                let verb: String
                switch fileOperationKind {
                case .copying: verb = "Copying"
                case .downloading: verb = "Downloading"
                case .uploading: verb = "Uploading"
                case .receiving: verb = "Receiving"
                case .decompressingAfterDownloading: verb = "Decompressing"
                default: verb = "Processing"
                }
                let count = max(fileTotalCount ?? 0, fileURL == nil ? 0 : 1)
                let files = count == 1 ? "1 file" : count > 1 ? "\(Self.grouped(Int64(count))) files" : "files"
                return "\(verb) \(files)…"
            }
            guard !isIndeterminate else { return "" }
            return "\(Self.groupedPercent(fractionCompleted))% completed"
        }
        set { Self.treeLock.held { notify(["localizedDescription"]) { descriptionOverride = newValue } } }
    }

    private static func grouped(_ number: Int64) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: NSNumber(value: number)) ?? String(number)
    }

    private static func groupedPercent(_ fraction: Double) -> String {
        let percent = (fraction * 100).rounded(.towardZero)
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: NSNumber(value: percent)) ?? String(percent)
    }

    private static func bytes(_ count: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowsNonnumericFormatting = false
        return formatter.string(fromByteCount: count)
    }

    private static func remaining(_ time: Double) -> String? {
        guard let seconds = Int64(exactly: time.rounded(.towardZero)) else { return nil }
        var rest = seconds
        var parts: [String] = []
        for (unit, size) in [("day", Int64(86400)), ("hour", 3600), ("minute", 60), ("second", 1)] {
            let count = rest / size
            rest %= size
            if count != 0 || (unit == "second" && parts.isEmpty) {
                parts.append("\(count) \(unit)\(count == 1 || count == -1 ? "" : "s")")
            }
        }
        return "About " + parts.joined(separator: ", ") + " remaining"
    }

    @objc(localizedAdditionalDescription)
    open var localizedAdditionalDescription: String! {
        get {
            Self.treeLock.lock()
            defer { Self.treeLock.unlock() }
            if let additionalOverride { return additionalOverride }
            var base = ""
            if !isIndeterminate {
                base = kind == .file ? "\(Self.bytes(completed)) of \(Self.bytes(total))" : "\(Self.grouped(completed)) of \(Self.grouped(total))"
            } else if kind == .file, let done = fileCompletedCount, let all = fileTotalCount {
                base = "\(done) of \(all) files"
            }
            let time = estimatedTimeRemaining.flatMap(Self.remaining)
            let rate = kind == .file && base.isEmpty ? throughput.map { Self.bytes(Int64($0)) + "/s" } : nil
            if let time {
                let text = rate.map { time + " (" + $0 + ")" } ?? time
                return base.isEmpty ? text : base + " — " + text
            }
            return base.isEmpty ? rate ?? "" : base
        }
        set { Self.treeLock.held { notify(["localizedAdditionalDescription"]) { additionalOverride = newValue } } }
    }

    private var cancellable = true
    private var pausable = false

    @objc(cancellable)
    open var isCancellable: Bool {
        @objc(isCancellable) get { Self.treeLock.held { cancellable } }
        set { Self.treeLock.held { notify(["cancellable"]) { cancellable = newValue } } }
    }

    @objc(pausable)
    open var isPausable: Bool {
        @objc(isPausable) get { Self.treeLock.held { pausable } }
        set { Self.treeLock.held { notify(["pausable"]) { pausable = newValue } } }
    }

    private var cancelled = false
    private var paused = false

    @objc(cancelled)
    open var isCancelled: Bool {
        @objc(isCancelled) get { Self.treeLock.held { cancelled } }
    }

    @objc(paused)
    open var isPaused: Bool {
        @objc(isPaused) get { Self.treeLock.held { paused } }
    }

    private var onCancel: (@Sendable () -> Void)?
    private var onPause: (@Sendable () -> Void)?
    private var onResume: (@Sendable () -> Void)?

    @objc(cancellationHandler)
    open var cancellationHandler: (@Sendable () -> Void)? {
        get { Self.treeLock.held { onCancel } }
        set {
            let deliverNow = Self.treeLock.held {
                onCancel = newValue
                return cancelled
            }
            if deliverNow { Self.deliver(newValue) }
        }
    }

    @objc(pausingHandler)
    open var pausingHandler: (@Sendable () -> Void)? {
        get { Self.treeLock.held { onPause } }
        set {
            let deliverNow = Self.treeLock.held {
                onPause = newValue
                return paused
            }
            if deliverNow { Self.deliver(newValue) }
        }
    }

    @objc(resumingHandler)
    open var resumingHandler: (@Sendable () -> Void)? {
        get { Self.treeLock.held { onResume } }
        set { Self.treeLock.held { onResume = newValue } }
    }

    private static func deliver(_ handler: (@Sendable () -> Void)?) {
        if let handler { DispatchQueue.global().async(execute: handler) }
    }

    @objc(indeterminate)
    open var isIndeterminate: Bool {
        @objc(isIndeterminate) get { Self.treeLock.held { total < 0 || completed < 0 || (total == 0 && completed == 0) } }
    }

    private static func fraction(total: Int64, completed: Int64, partial: Double) -> Double {
        guard total >= 0, completed >= 0 else { return 0 }
        if total == 0 { return completed > 0 ? 1 : 0 }
        return max(0, (Double(completed) + partial) / Double(total))
    }

    @objc(fractionCompleted)
    open var fractionCompleted: Double {
        Self.treeLock.held { Self.fraction(total: total, completed: completed, partial: partial) }
    }

    @objc(finished)
    open var isFinished: Bool {
        @objc(isFinished) get { Self.treeLock.held { !isIndeterminate && completed >= total } }
    }

    @objc(cancel)
    open func cancel() {
        let (handler, descendants) = Self.treeLock.held {
            if !cancelled { notify(["cancelled"]) { cancelled = true } }
            return (onCancel, children)
        }
        for child in descendants { child.cancel() }
        Self.deliver(handler)
    }

    @objc(pause)
    open func pause() {
        let (handler, descendants) = Self.treeLock.held {
            if !paused { notify(["paused"]) { paused = true } }
            return (onPause, children)
        }
        for child in descendants { child.pause() }
        Self.deliver(handler)
    }

    @objc(resume)
    open func resume() {
        let (handler, descendants) = Self.treeLock.held {
            if paused { notify(["paused"]) { paused = false } }
            return (onResume, children)
        }
        for child in descendants { child.resume() }
        Self.deliver(handler)
    }

    @objc(userInfo)
    open var userInfo: [ProgressUserInfoKey: Any] { Self.treeLock.held { info } }

    @objc(setUserInfoObject:forKey:)
    open func setUserInfoObject(_ objectOrNil: Any?, forKey key: ProgressUserInfoKey) {
        let keys: [String]
        switch key {
        case .fileOperationKindKey, .fileURLKey:
            keys = ["localizedDescription"]
        case .fileTotalCountKey:
            keys = Self.descriptionKeys
        case .fileCompletedCountKey, .throughputKey, .estimatedTimeRemainingKey:
            keys = ["localizedAdditionalDescription"]
        default:
            keys = []
        }
        Self.treeLock.held {
            notify(keys) {
                info[key] = objectOrNil.map(Self.bridgedInfoValue)
            }
        }
    }

    private static func bridgedInfoValue(_ object: Any) -> Any {
        if Swift.type(of: object) == FileOperationKind.self, let operation = object as? FileOperationKind {
            return operation.rawValue as NSString
        }
        if Swift.type(of: object) == URL.self, let url = object as? URL {
            return url as NSURL
        }
        return object as AnyObject
    }

    private var storedKind: ProgressKind?
    @objc(kind)
    open var kind: ProgressKind? {
        get { Self.treeLock.held { storedKind } }
        set { Self.treeLock.held { notify(["kind"] + Self.descriptionKeys) { storedKind = newValue } } }
    }

    @objc(fileOperationKind)
    open var fileOperationKind: Progress.FileOperationKind? {
        get { (userInfo[.fileOperationKindKey] as? String).map(FileOperationKind.init(rawValue:)) }
        set { setUserInfoObject(newValue, forKey: .fileOperationKindKey) }
    }

    @objc(fileURL)
    open var fileURL: URL? {
        get { userInfo[.fileURLKey].map { $0 as! URL } }
        set { setUserInfoObject(newValue, forKey: .fileURLKey) }
    }

    private func number(_ key: ProgressUserInfoKey) -> NSNumber? {
        guard let value = userInfo[key] else { return nil }
        if let number = value as? NSNumber { return number }
        if let string = value as? NSString { return NSNumber(value: string.doubleValue) }
        return nil
    }

    public var estimatedTimeRemaining: TimeInterval? {
        get { number(.estimatedTimeRemainingKey)?.doubleValue }
        set { setUserInfoObject(newValue.map { NSNumber(value: $0) }, forKey: .estimatedTimeRemainingKey) }
    }

    public var throughput: Int? {
        get { number(.throughputKey)?.intValue }
        set { setUserInfoObject(newValue.map { NSNumber(value: $0) }, forKey: .throughputKey) }
    }

    public var fileTotalCount: Int? {
        get { number(.fileTotalCountKey)?.intValue }
        set { setUserInfoObject(newValue.map { NSNumber(value: $0) }, forKey: .fileTotalCountKey) }
    }

    public var fileCompletedCount: Int? {
        get { number(.fileCompletedCountKey)?.intValue }
        set { setUserInfoObject(newValue.map { NSNumber(value: $0) }, forKey: .fileCompletedCountKey) }
    }

    @objc(estimatedTimeRemaining) private var objcEstimatedTimeRemaining: NSNumber? { number(.estimatedTimeRemainingKey) }
    @objc(throughput) private var objcThroughput: NSNumber? { number(.throughputKey) }
    @objc(fileTotalCount) private var objcFileTotalCount: NSNumber? { number(.fileTotalCountKey) }
    @objc(fileCompletedCount) private var objcFileCompletedCount: NSNumber? { number(.fileCompletedCountKey) }

    open override class func automaticallyNotifiesObservers(forKey key: String) -> Bool { false }

    open override var description: String {
        Self.treeLock.held { describeTree(depth: 0) }
    }

    private func describeTree(depth: Int) -> String {
        let indent = String(repeating: "  ", count: depth)
        let parentAddress = parent.map { UInt(bitPattern: Unmanaged.passUnretained($0).toOpaque()) } ?? 0
        let fraction = String(format: "%.4f", fractionCompleted)
        let line = "\(indent)\(super.description) : Parent: 0x\(String(parentAddress, radix: 16)) (portion: \(portion)) / Fraction completed: \(fraction) / Completed: \(completed) of \(total)  "
        return ([line] + children.map { $0.describeTree(depth: depth + 1) }).joined(separator: "\n")
    }

}

@objc(NSProgressReporting)
public protocol ProgressReporting: NSObjectProtocol {
    @objc(progress)
    var progress: Progress { get }
}

extension ProgressKind {
    public static let file: ProgressKind = ProgressKind("NSProgressKindFile")
}

extension ProgressUserInfoKey {
    public static let estimatedTimeRemainingKey: ProgressUserInfoKey = ProgressUserInfoKey("NSProgressEstimatedTimeRemainingKey")

    public static let throughputKey: ProgressUserInfoKey = ProgressUserInfoKey("NSProgressThroughputKey")

    public static let fileCompletedCountKey: ProgressUserInfoKey = ProgressUserInfoKey("NSProgressFileCompletedCountKey")

    public static let fileOperationKindKey: ProgressUserInfoKey = ProgressUserInfoKey("NSProgressFileOperationKindKey")

    public static let fileTotalCountKey: ProgressUserInfoKey = ProgressUserInfoKey("NSProgressFileTotalCountKey")

    public static let fileURLKey: ProgressUserInfoKey = ProgressUserInfoKey("NSProgressFileURLKey")
}

extension Progress.FileOperationKind {
    public static let copying: Progress.FileOperationKind = Progress.FileOperationKind("NSProgressFileOperationKindCopying")

    public static let decompressingAfterDownloading: Progress.FileOperationKind = Progress.FileOperationKind("NSProgressFileOperationKindDecompressingAfterDownloading")

    public static let downloading: Progress.FileOperationKind = Progress.FileOperationKind("NSProgressFileOperationKindDownloading")

    public static let uploading: Progress.FileOperationKind = Progress.FileOperationKind("NSProgressFileOperationKindUploading")

    public static let receiving: Progress.FileOperationKind = Progress.FileOperationKind("NSProgressFileOperationKindReceiving")
}
