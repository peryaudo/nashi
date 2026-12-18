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

// Exact reduced ratios preserve the rounding of the count and weighted-fraction
// observations. The large weighted ratios use a 32-bit fractional grid when
// their reduced numerator or denominator exceeds the unsigned 64-bit representation.
private struct ProgressRatio: Sendable {
    private let terms: (numerator: Int128, denominator: Int128)?
    let value: Double
    private let fixedPoint: Bool

    init(_ numerator: Int128, _ denominator: Int128 = 1, fixedPoint: Bool = false) {
        let divisor = Self.gcd(numerator, denominator)
        let n = numerator / divisor
        let d = denominator / divisor
        terms = (n, d)
        value = Double(n) / Double(d)
        self.fixedPoint = fixedPoint
    }

    private init(approximate: Double) {
        terms = nil
        value = approximate
        fixedPoint = true
    }

    private static func gcd(_ numerator: Int128, _ denominator: Int128) -> Int128 {
        var a = denominator
        var b = abs(numerator % denominator)
        while b != 0 {
            (a, b) = (b, a % b)
        }
        return a
    }

    static let zero = ProgressRatio(0)
    static let one = ProgressRatio(1)

    static func + (lhs: Self, rhs: Self) -> Self {
        guard let l = lhs.terms, let r = rhs.terms else {
            return Self(approximate: lhs.value + rhs.value)
        }
        let divisor = gcd(l.denominator, r.denominator)
        let lScale = r.denominator / divisor
        let rScale = l.denominator / divisor
        let (left, leftOverflow) = l.numerator.multipliedReportingOverflow(by: lScale)
        let (right, rightOverflow) = r.numerator.multipliedReportingOverflow(by: rScale)
        let (numerator, sumOverflow) = left.addingReportingOverflow(right)
        let (denominator, denominatorOverflow) = l.denominator.multipliedReportingOverflow(by: lScale)
        if leftOverflow || rightOverflow || sumOverflow || denominatorOverflow {
            return Self(approximate: lhs.value + rhs.value)
        }
        return Self(numerator, denominator, fixedPoint: lhs.fixedPoint || rhs.fixedPoint)
    }

    static func - (lhs: Self, rhs: Self) -> Self {
        lhs + rhs.multiplied(by: Self(-1))
    }

    func multiplied(by other: Self) -> Self {
        guard let l = terms, let r = other.terms else {
            return Self(approximate: value * other.value)
        }
        let leftDivisor = Self.gcd(l.numerator, r.denominator)
        let rightDivisor = Self.gcd(r.numerator, l.denominator)
        let (n, nOverflow) = (l.numerator / leftDivisor).multipliedReportingOverflow(by: r.numerator / rightDivisor)
        let (d, dOverflow) = (l.denominator / rightDivisor).multipliedReportingOverflow(by: r.denominator / leftDivisor)
        if nOverflow || dOverflow {
            return Self(approximate: value * other.value)
        }
        return Self(n, d, fixedPoint: fixedPoint || other.fixedPoint)
    }

    var clampedToUnit: Self {
        if let terms {
            if terms.numerator <= 0 { return .zero }
            if terms.numerator >= terms.denominator { return .one }
            return self
        }
        if value <= 0 { return .zero }
        return value >= 1 ? .one : self
    }

    func fittingCountRange() -> Self {
        if !fixedPoint, let terms,
           UInt64(exactly: terms.numerator) != nil,
           UInt64(exactly: terms.denominator) != nil {
            return self
        }
        let denominator = Int128(1) << 32
        if let terms, terms.numerator >= 0 {
            let numerator = UInt128(terms.numerator).multipliedFullWidth(by: UInt128(denominator))
            let divisor = UInt128(terms.denominator)
            if numerator.high < divisor,
               let truncated = Int128(exactly: divisor.dividingFullWidth(numerator).quotient) {
                return Self(truncated, denominator, fixedPoint: true)
            }
        }
        let scaled = (value * Double(denominator)).rounded(.towardZero)
        if let numerator = Int128(exactly: scaled) {
            return Self(numerator, denominator, fixedPoint: true)
        }
        return Self(approximate: scaled / Double(denominator))
    }
}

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
    private var partial = ProgressRatio.zero
    private weak var parent: Progress?
    private var hasParent = false
    private var portion: Int64 = 0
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
            Self.treeLock.held { completedUnitCount &+= frame.pending }
        }
    }

    @objc(addChild:withPendingUnitCount:)
    open func addChild(_ child: Progress, withPendingUnitCount inUnitCount: Int64) {
        Self.treeLock.lock()
        defer { Self.treeLock.unlock() }
        precondition(!child.hasParent)
        child.hasParent = true
        child.parent = self
        child.portion = inUnitCount
        children.append(child)
        childChanged(child, previous: .zero, wasFinished: false)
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

    private func updateCounts(total newTotal: Int64, completed newCompleted: Int64, partial newPartial: ProgressRatio) {
        let oldRatio = Self.fraction(total: total, completed: completed, partial: partial)
        let oldFinished = isFinished
        let oldIndeterminate = isIndeterminate
        let newIndeterminate = newTotal < 0 || newCompleted < 0 || (newTotal == 0 && newCompleted == 0)
        let newRatio = Self.fraction(total: newTotal, completed: newCompleted, partial: newPartial)
        let newFinished = !newIndeterminate && newCompleted >= newTotal
        var keys: [String] = []
        if oldRatio.value != newRatio.value { keys += ["fractionCompleted"] + Self.descriptionKeys }
        if total != newTotal { keys += ["totalUnitCount"] + Self.descriptionKeys }
        if completed != newCompleted { keys += ["completedUnitCount"] + Self.descriptionKeys }
        if oldFinished != newFinished { keys.append("finished") }
        if oldIndeterminate != newIndeterminate { keys.append("indeterminate") }
        notify(keys) {
            total = newTotal
            completed = newCompleted
            partial = newPartial
        }
        if oldRatio.value != newRatio.value || oldFinished != newFinished {
            parent?.childChanged(self, previous: oldRatio, wasFinished: oldFinished)
        }
    }

    private func contribution(_ ratio: ProgressRatio, portion: Int64) -> ProgressRatio {
        guard portion > 0, ratio.value > 0 else { return .zero }
        let units = ratio.clampedToUnit.multiplied(by: ProgressRatio(Int128(portion)))
        guard total > 0 else { return units }
        let normalized = units.multiplied(by: ProgressRatio(1, Int128(total))).fittingCountRange()
        return normalized.multiplied(by: ProgressRatio(Int128(total)))
    }

    private func childChanged(_ child: Progress, previous: ProgressRatio, wasFinished: Bool) {
        let oldContribution = contribution(previous, portion: child.portion)
        let current = Self.fraction(total: child.total, completed: child.completed, partial: child.partial)
        let newContribution = contribution(current, portion: child.portion)
        let finishes = child.isFinished && !wasFinished
        if oldContribution.value == newContribution.value && !finishes { return }
        var nextPartial = partial + newContribution - oldContribution
        var nextCompleted = completed
        if finishes {
            nextCompleted &+= child.portion
            nextPartial = nextPartial - newContribution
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
        precondition(time.isFinite, "Progress remaining time must be finite")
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

    private static func fraction(total: Int64, completed: Int64, partial: ProgressRatio) -> ProgressRatio {
        guard total >= 0, completed >= 0 else { return .zero }
        if total == 0 { return completed > 0 ? .one : .zero }
        let result = (ProgressRatio(Int128(completed)) + partial).multiplied(by: ProgressRatio(1, Int128(total)))
        return result.value > 0 ? result.fittingCountRange() : .zero
    }

    @objc(fractionCompleted)
    open var fractionCompleted: Double {
        Self.treeLock.held { Self.fraction(total: total, completed: completed, partial: partial).value }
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
        case .fileURLKey:
            keys = ["localizedDescription"]
        case .fileOperationKindKey, .fileTotalCountKey, .fileCompletedCountKey:
            keys = Self.descriptionKeys
        case .throughputKey, .estimatedTimeRemainingKey:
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

    private func integerInfo(_ key: ProgressUserInfoKey) -> Int? {
        guard let number = number(key) else { return nil }
        if let decimal = number as? NSDecimalNumber, decimal.decimalValue.isFinite {
            let value = decimal.decimalValue
            let magnitude = NSDecimalNumber(decimal: value.magnitude).uint64Value
            let bits = value < 0 ? UInt64(0) &- magnitude : magnitude
            return Int(truncatingIfNeeded: bits)
        }
        return number.intValue
    }

    public var estimatedTimeRemaining: TimeInterval? {
        get { number(.estimatedTimeRemainingKey)?.doubleValue }
        set { setUserInfoObject(newValue.map { NSNumber(value: $0) }, forKey: .estimatedTimeRemainingKey) }
    }

    public var throughput: Int? {
        get { integerInfo(.throughputKey) }
        set { setUserInfoObject(newValue.map { NSNumber(value: $0) }, forKey: .throughputKey) }
    }

    public var fileTotalCount: Int? {
        get { integerInfo(.fileTotalCountKey) }
        set { setUserInfoObject(newValue.map { NSNumber(value: $0) }, forKey: .fileTotalCountKey) }
    }

    public var fileCompletedCount: Int? {
        get { integerInfo(.fileCompletedCountKey) }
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
