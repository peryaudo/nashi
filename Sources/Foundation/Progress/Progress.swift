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

// Retain the common denominator of weighted sums while it fits the
// representation. Progress's observed bit patterns distinguish this from
// reducing every representable result before conversion to Double.
private struct ProgressRatio: Sendable {
    private let terms: (numerator: Int128, denominator: Int128)?
    let value: Double

    init(_ numerator: Int128, _ denominator: Int128 = 1) {
        terms = (numerator, denominator)
        value = Double(numerator) / Double(denominator)
    }

    private init(approximate: Double) {
        terms = nil
        value = approximate
    }

    private static let gridDenominator = Int128(1) << 32

    private static func quantized(_ value: Double) -> Self {
        let scaled = (value * Double(gridDenominator)).rounded(.towardZero)
        if let numerator = Int128(exactly: scaled) {
            return Self(numerator, gridDenominator)
        }
        // Above this magnitude binary64 has no fractional precision left.
        if let integer = Int128(exactly: value.rounded(.towardZero)) {
            return Self(integer)
        }
        return Self(approximate: value)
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
            return Self.quantized(lhs.value + rhs.value)
        }
        let divisor = gcd(l.denominator, r.denominator)
        let lScale = r.denominator / divisor
        let rScale = l.denominator / divisor
        let (left, leftOverflow) = l.numerator.multipliedReportingOverflow(by: lScale)
        let (right, rightOverflow) = r.numerator.multipliedReportingOverflow(by: rScale)
        let (numerator, sumOverflow) = left.addingReportingOverflow(right)
        let (denominator, denominatorOverflow) = l.denominator.multipliedReportingOverflow(by: lScale)
        if leftOverflow || rightOverflow || sumOverflow || denominatorOverflow {
            return Self.quantized(lhs.value + rhs.value)
        }
        return Self(numerator, denominator)
    }

    static func - (lhs: Self, rhs: Self) -> Self {
        lhs + rhs.multiplied(by: Self(-1))
    }

    func multiplied(by other: Self) -> Self {
        guard let l = terms, let r = other.terms else {
            return Self.quantized(value * other.value)
        }
        let (rawNumerator, rawNOverflow) = l.numerator.multipliedReportingOverflow(by: r.numerator)
        let (rawDenominator, rawDOverflow) = l.denominator.multipliedReportingOverflow(by: r.denominator)
        if !rawNOverflow && !rawDOverflow {
            return Self(rawNumerator, rawDenominator)
        }
        let leftDivisor = Self.gcd(l.numerator, r.denominator)
        let rightDivisor = Self.gcd(r.numerator, l.denominator)
        let (n, nOverflow) = (l.numerator / leftDivisor).multipliedReportingOverflow(by: r.numerator / rightDivisor)
        let (d, dOverflow) = (l.denominator / rightDivisor).multipliedReportingOverflow(by: r.denominator / leftDivisor)
        if nOverflow || dOverflow {
            return Self.quantized(value * other.value)
        }
        return Self(n, d)
    }

    var flooredAtZero: Self {
        value < 0 ? .zero : self
    }

    func fittingCountRange(signed: Bool = false) -> Self {
        let limit = signed ? UInt128(Int64.max) : UInt128(UInt64.max)
        if let terms {
            if terms.numerator.magnitude <= limit && UInt128(terms.denominator) <= limit {
                return self
            }
            let common = Self.gcd(terms.numerator, terms.denominator)
            let reduced = Self(terms.numerator / common, terms.denominator / common)
            if let reducedTerms = reduced.terms,
               reducedTerms.numerator.magnitude <= limit,
               UInt128(reducedTerms.denominator) <= limit {
                return reduced
            }
            let numerator = terms.numerator.magnitude.multipliedFullWidth(by: UInt128(Self.gridDenominator))
            let divisor = UInt128(terms.denominator)
            if numerator.high < divisor,
               let truncated = Int128(exactly: divisor.dividingFullWidth(numerator).quotient) {
                return Self(terms.numerator < 0 ? -truncated : truncated, Self.gridDenominator)
            }
        }
        return Self.quantized(value)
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
    // A count change reserves its gross contribution before subsequent observers run.
    // The scheduled value remains after completion so a later rewind subtracts
    // its share without undoing the completed-unit credit.
    private final class ParentLink {
        weak var parent: Progress?
        let portion: Int64
        var scheduled: WeightedContribution?

        init(parent: Progress, portion: Int64) {
            self.parent = parent
            self.portion = portion
        }
    }

    // A partial fraction is normalized by the parent's positive total.
    // While that total is nonpositive, retain the corresponding units.
    private struct WeightedContribution {
        let ratio: ProgressRatio
        let total: Int64

        func rescaled(to newTotal: Int64) -> ProgressRatio {
            if total == newTotal { return ratio }
            let units = total > 0 ? ratio.multiplied(by: ProgressRatio(Int128(total))) : ratio
            if newTotal <= 0 { return units }
            return units.multiplied(by: ProgressRatio(1, Int128(newTotal))).fittingCountRange()
        }
    }

    private struct ParentUpdate {
        let parent: Progress
        let child: Progress
        let previous: WeightedContribution
        let current: WeightedContribution
        let completedDelta: Int64
        let finishes: Bool

        func apply() {
            parent.childChanged(self)
        }
    }

    private var parentLink: ParentLink?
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
            changeCounts { $0.completed &+= frame.pending }
        }
    }

    @objc(addChild:withPendingUnitCount:)
    open func addChild(_ child: Progress, withPendingUnitCount inUnitCount: Int64) {
        let update = Self.treeLock.held {
            precondition(child.parentLink == nil)
            child.parentLink = ParentLink(parent: self, portion: inUnitCount)
            children.append(child)
            let state = child.attachmentCounts.map {
                Counts(total: $0.total, completed: $0.completed, partial: .zero)
            } ?? child.countState
            return child.scheduleParentUpdate(state, finishes: state.finished)
        }
        update?.apply()
        let (cancelled, paused) = Self.treeLock.held { (self.cancelled, self.paused) }
        if cancelled { child.cancel() }
        if paused { child.pause() }
    }

    /// The counts a new parent takes in place of this progress's own, if a subclass has any.
    internal var attachmentCounts: (total: Int64, completed: Int64)? { nil }

    /// One more completed unit, for a progress that has counts.
    internal func completeUnit() {
        changeCounts {
            if $0.total != 0 || $0.completed != 0 { $0.completed &+= 1 }
        }
    }

    public func performAsCurrent<ReturnType>(withPendingUnitCount unitCount: Int64, using work: () throws -> ReturnType) rethrows -> ReturnType {
        becomeCurrent(withPendingUnitCount: unitCount)
        defer { resignCurrent() }
        return try work()
    }

    // The callbacks can read or mutate any Progress, including on another
    // thread. Only the state mutation between the two notifications is locked.
    @discardableResult
    private func notify<Result>(_ keys: [String], _ change: () -> Result) -> Result {
        for key in keys { willChangeValue(forKey: key) }
        let result = Self.treeLock.held(change)
        for key in keys.reversed() { didChangeValue(forKey: key) }
        return result
    }

    private static let descriptionKeys = ["localizedDescription", "localizedAdditionalDescription"]

    private struct Counts {
        var total: Int64
        var completed: Int64
        var partial: ProgressRatio

        var ratio: ProgressRatio {
            Progress.fraction(total: total, completed: completed, partial: partial)
        }

        var indeterminate: Bool {
            total < 0 || completed < 0 || (total == 0 && completed == 0)
        }

        var finished: Bool { !indeterminate && completed >= total }
    }

    private var countState: Counts {
        get { Counts(total: total, completed: completed, partial: partial) }
        set {
            total = newValue.total
            completed = newValue.completed
            partial = newValue.partial
        }
    }

    private struct CountUpdate {
        let state: Counts
        var account: (() -> Void)? = nil
    }

    private static func changedKeys(from old: Counts, to new: Counts) -> [String] {
        var keys: [String] = []
        if old.ratio.value != new.ratio.value { keys += ["fractionCompleted"] + descriptionKeys }
        if old.total != new.total { keys += ["totalUnitCount"] + descriptionKeys }
        if old.completed != new.completed { keys += ["completedUnitCount"] + descriptionKeys }
        if old.finished != new.finished { keys.append("finished") }
        if old.indeterminate != new.indeterminate { keys.append("indeterminate") }
        return keys
    }

    // A prior observer may mutate either the counts or a child link. Replan
    // against the current state before committing, announcing any new keys.
    // The finite set of keys (including repeated description notifications)
    // bounds the number of planning passes.
    private func updateCounts(_ proposed: () -> CountUpdate) {
        var announced: [String] = []
        var parentUpdate: ParentUpdate?
        while true {
            Self.treeLock.lock()
            let old = countState
            let update = proposed()
            let new = update.state
            var remaining = announced
            let missing = Self.changedKeys(from: old, to: new).filter { key in
                guard let index = remaining.firstIndex(of: key) else { return true }
                remaining.remove(at: index)
                return false
            }
            if !missing.isEmpty {
                Self.treeLock.unlock()
                for key in missing {
                    announced.append(key)
                    willChangeValue(forKey: key)
                }
                continue
            }
            countState = new
            update.account?()
            if old.ratio.value != new.ratio.value || old.finished != new.finished {
                // The TypeIndex oracle records another credit when the finished
                // child's fraction changes, including above one.
                let finishes = new.finished && (!old.finished || new.ratio.value >= 1)
                parentUpdate = scheduleParentUpdate(new, finishes: finishes)
            }
            Self.treeLock.unlock()
            break
        }
        // The oracle delivers the child's subsequent notifications before
        // propagating that setter's reserved contribution to its parent.
        for key in announced.reversed() { didChangeValue(forKey: key) }
        parentUpdate?.apply()
    }

    private func changeCounts(_ change: (inout Counts) -> Void) {
        updateCounts {
            var state = countState
            let previous = state.total
            change(&state)
            if previous != state.total {
                state.partial = WeightedContribution(ratio: state.partial, total: previous).rescaled(to: state.total)
            }
            return CountUpdate(state: state)
        }
    }

    private func contribution(_ ratio: ProgressRatio, portion: Int64) -> WeightedContribution {
        guard portion != 0 else { return WeightedContribution(ratio: .zero, total: total) }
        // A child past its total is remembered whole, though a finished child's share is
        // credited as units (the probe TaskProgress/body_missing_declared_length).
        let units = ratio.flooredAtZero.multiplied(by: ProgressRatio(Int128(portion)))
        let fraction = total > 0 ? units.multiplied(by: ProgressRatio(1, Int128(total))).fittingCountRange() : units
        return WeightedContribution(ratio: fraction, total: total)
    }

    // Reserve the immutable incoming and outgoing shares under treeLock.
    // Reentrant setters reserve their own transitions before their callbacks
    // even while an earlier update has not yet reached the parent.
    private func scheduleParentUpdate(_ state: Counts, finishes: Bool) -> ParentUpdate? {
        guard let link = parentLink, let parent = link.parent else { return nil }
        let gross = parent.contribution(state.ratio, portion: link.portion)
        let previous = link.scheduled ?? WeightedContribution(ratio: .zero, total: gross.total)
        guard gross.ratio.value != previous.rescaled(to: gross.total).value || finishes else { return nil }
        link.scheduled = gross
        return ParentUpdate(parent: parent, child: self,
                            previous: previous, current: gross,
                            completedDelta: finishes ? link.portion : 0,
                            finishes: finishes)
    }

    private func childChanged(_ update: ParentUpdate) {
        updateCounts {
            var state = countState
            let previous = update.previous.rescaled(to: state.total)
            let current = update.current.rescaled(to: state.total)
            // Removing the old share and adding the new one retain the
            // common denominator until a representation overflow. Finishing
            // then transfers the full share from partial work to unit counts.
            if previous.value != 0 {
                state.partial = (state.partial - previous).fittingCountRange(signed: true)
            }
            state.partial = (state.partial + current).fittingCountRange()
            if update.finishes && current.value != 0 {
                state.partial = (state.partial - current).fittingCountRange(signed: true)
            }
            state.completed &+= update.completedDelta
            return CountUpdate(state: state, account: {
                if update.finishes { self.children.removeAll { $0 === update.child } }
            })
        }
    }

    @objc(totalUnitCount)
    open var totalUnitCount: Int64 {
        get { Self.treeLock.held { total } }
        set { changeCounts { $0.total = newValue } }
    }

    @objc(completedUnitCount)
    open var completedUnitCount: Int64 {
        get { Self.treeLock.held { completed } }
        set { changeCounts { $0.completed = newValue } }
    }

    @objc(localizedDescription)
    open var localizedDescription: String! {
        get {
            if let overrideText = Self.treeLock.held({ descriptionOverride }) { return overrideText }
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
                let explicitCount = fileTotalCount ?? 0
                let count = explicitCount != 0 ? explicitCount : fileURL == nil ? 0 : 1
                let files = count == 0 ? "files" : "\(count) \(count.magnitude == 1 ? "file" : "files")"
                return "\(verb) \(files)…"
            }
            guard !isIndeterminate else { return "" }
            return "\(Self.groupedPercent(fractionCompleted))% completed"
        }
        set { notify(["localizedDescription"]) { descriptionOverride = newValue } }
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

    private static func rateDescription(_ rate: Int) -> String {
        if rate < 0 {
            return String(UInt(bitPattern: rate)) + "/s"
        }
        return ByteCountFormatter.string(fromByteCount: Int64(rate), countStyle: .file) + "/s"
    }

    private static func remaining(_ time: Double) -> String? {
        precondition(time.isFinite, "Progress remaining time must be finite")
        guard let seconds = Int64(exactly: time.rounded(.towardZero)) else { return "About 0 minutes remaining" }
        var rest = seconds.magnitude
        var parts: [String] = []
        for (unit, size) in [("day", UInt64(86400)), ("hour", 3600), ("minute", 60), ("second", 1)] {
            let count = rest / size
            rest %= size
            if count != 0 || (unit == "second" && parts.isEmpty) {
                let sign = seconds < 0 && parts.isEmpty ? "-" : ""
                parts.append("\(sign)\(count) \(unit)\(count == 1 ? "" : "s")")
            }
        }
        return "About " + parts.joined(separator: ", ") + " remaining"
    }

    @objc(localizedAdditionalDescription)
    open var localizedAdditionalDescription: String! {
        get {
            let (overrideText, state) = Self.treeLock.held { (additionalOverride, countState) }
            if let overrideText { return overrideText }
            var base = ""
            if !isIndeterminate {
                base = kind == .file ? "\(Self.bytes(state.completed)) of \(Self.bytes(state.total))" : "\(Self.grouped(state.completed)) of \(Self.grouped(state.total))"
            } else if kind == .file, let done = fileCompletedCount, let all = fileTotalCount {
                base = "\(done) of \(all) \(all.magnitude == 1 ? "file" : "files")"
            }
            let time = estimatedTimeRemaining.flatMap(Self.remaining)
            let rate = kind == .file && base.isEmpty ? throughput.map(Self.rateDescription) : nil
            if let time {
                let text = rate.map { time + " (" + $0 + ")" } ?? time
                return base.isEmpty ? text : base + " — " + text
            }
            return base.isEmpty ? rate ?? "" : base
        }
        set { notify(["localizedAdditionalDescription"]) { additionalOverride = newValue } }
    }

    private var cancellable = true
    private var pausable = false

    @objc(cancellable)
    open var isCancellable: Bool {
        @objc(isCancellable) get { Self.treeLock.held { cancellable } }
        set {
            guard Self.treeLock.held({ cancellable != newValue }) else { return }
            notify(["cancellable"]) { cancellable = newValue }
        }
    }

    @objc(pausable)
    open var isPausable: Bool {
        @objc(isPausable) get { Self.treeLock.held { pausable } }
        set {
            guard Self.treeLock.held({ pausable != newValue }) else { return }
            notify(["pausable"]) { pausable = newValue }
        }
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
            let (replaced, deliverNow) = Self.treeLock.held {
                let replaced = onCancel
                onCancel = newValue
                return (replaced, cancelled)
            }
            withExtendedLifetime(replaced) {}
            if deliverNow { Self.deliver(newValue) }
        }
    }

    @objc(pausingHandler)
    open var pausingHandler: (@Sendable () -> Void)? {
        get { Self.treeLock.held { onPause } }
        set {
            let (replaced, deliverNow) = Self.treeLock.held {
                let replaced = onPause
                onPause = newValue
                return (replaced, paused)
            }
            withExtendedLifetime(replaced) {}
            if deliverNow { Self.deliver(newValue) }
        }
    }

    @objc(resumingHandler)
    open var resumingHandler: (@Sendable () -> Void)? {
        get { Self.treeLock.held { onResume } }
        set {
            let replaced = Self.treeLock.held {
                let replaced = onResume
                onResume = newValue
                return replaced
            }
            withExtendedLifetime(replaced) {}
        }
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
        let result = ProgressRatio(Int128(completed), Int128(total)) + partial
        return result.value >= 0 ? result.fittingCountRange() : .zero
    }

    @objc(fractionCompleted)
    open var fractionCompleted: Double {
        Self.treeLock.held { Self.fraction(total: total, completed: completed, partial: partial).value }
    }

    @objc(finished)
    open var isFinished: Bool {
        @objc(isFinished) get { Self.treeLock.held { countState.finished } }
    }

    @objc(cancel)
    open func cancel() {
        let keys = Self.treeLock.held { cancelled ? [] : ["cancelled"] }
        let (handler, descendants) = notify(keys) {
            cancelled = true
            return (onCancel, children)
        }
        for child in descendants { child.cancel() }
        Self.deliver(handler)
    }

    @objc(pause)
    open func pause() {
        let keys = Self.treeLock.held { paused ? [] : ["paused"] }
        let (handler, descendants) = notify(keys) {
            paused = true
            return (onPause, children)
        }
        for child in descendants { child.pause() }
        Self.deliver(handler)
    }

    @objc(resume)
    open func resume() {
        let keys = Self.treeLock.held { paused ? ["paused"] : [] }
        let (handler, descendants) = notify(keys) {
            paused = false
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
        let value = objectOrNil.map(Self.bridgedInfoValue)
        let replaced = notify(keys) {
            if let value {
                return info.updateValue(value, forKey: key)
            }
            return info.removeValue(forKey: key)
        }
        withExtendedLifetime(replaced) {}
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
        set {
            guard Self.treeLock.held({ storedKind != newValue }) else { return }
            notify(["kind"] + Self.descriptionKeys) { storedKind = newValue }
        }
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

    // docs/spec/Foundation/Progress.md Q34: the oracle disables automatic KVO
    // for every queried key, including unknown and subclass-defined keys.
    open override class func automaticallyNotifiesObservers(forKey key: String) -> Bool { false }

    open override var description: String {
        describeTree(depth: 0)
    }

    private func describeTree(depth: Int) -> String {
        let indent = String(repeating: "  ", count: depth)
        let (parentAddress, portion, state, descendants) = Self.treeLock.held {
            let address = parentLink?.parent.map { UInt(bitPattern: Unmanaged.passUnretained($0).toOpaque()) } ?? 0
            return (address, parentLink?.portion ?? 0, countState, children)
        }
        let fraction = String(format: "%.4f", fractionCompleted)
        let line = "\(indent)\(super.description) : Parent: 0x\(String(parentAddress, radix: 16)) (portion: \(portion)) / Fraction completed: \(fraction) / Completed: \(state.completed) of \(state.total)  "
        return ([line] + descendants.map { $0.describeTree(depth: depth + 1) }).joined(separator: "\n")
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
