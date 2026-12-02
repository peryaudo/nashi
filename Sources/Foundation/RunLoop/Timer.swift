// SPDX-License-Identifier: Apache-2.0
// The timer class, from https://developer.apple.com/documentation/foundation/timer and the pages
// of its members; docs/spec/Foundation/RunLoop.md states every behavior and where it is taken
// from. A member whose signature names Date has no selector yet, since the type converts to no
// Objective-C class, and the initializers that Objective-C spells as class methods have none
// because an initializer cannot carry such a selector. A result may be discarded, as the result
// of every method that Swift imports from Objective-C may. The two members that take an
// invocation name its class as NSInvocation.h says.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSTimer)
open class Timer: NSObject {
    // All of it is read and written with RunLoopLock held.
    internal var valid: Bool
    internal var firing = false
    internal let repeats: Bool
    internal let interval: TimeInterval
    internal var allowance: TimeInterval = 0
    /// The fire date as it is read back, and the time on the loop's clock the timer is due at,
    /// which is never earlier than the moment the date was given.
    internal var nextFireDate: TimeInterval
    internal var fireNanoseconds: Int64
    internal var block: (@Sendable (Timer) -> Void)?
    internal var target: Any?
    internal var selector: Selector?
    internal var info: Any?
    internal weak var loop: RunLoop?
    internal var modeNames: [String] = []

    @objc(scheduledTimerWithTimeInterval:repeats:block:)
    @discardableResult
    open class func scheduledTimer(withTimeInterval interval: TimeInterval, repeats: Bool, block: @escaping @Sendable (Timer) -> Void) -> Timer {
        let timer = Timer(timeInterval: interval, repeats: repeats, block: block)
        RunLoop.current.add(timer, forMode: .default)
        return timer
    }

    @objc(scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:)
    @discardableResult
    open class func scheduledTimer(timeInterval ti: TimeInterval, target aTarget: Any, selector aSelector: Selector, userInfo: Any?, repeats yesOrNo: Bool) -> Timer {
        let timer = Timer(timeInterval: ti, target: aTarget, selector: aSelector, userInfo: userInfo, repeats: yesOrNo)
        RunLoop.current.add(timer, forMode: .default)
        return timer
    }

    @objc(scheduledTimerWithTimeInterval:invocation:repeats:)
    @discardableResult
    open class func scheduledTimer(timeInterval ti: TimeInterval, invocation: _NashiInvocation, repeats yesOrNo: Bool) -> Timer {
        nashiUnimplemented("Timer.scheduledTimer(timeInterval:invocation:repeats:)")
    }

    public convenience init(timeInterval ti: TimeInterval, invocation: _NashiInvocation, repeats yesOrNo: Bool) {
        nashiUnimplemented("Timer.init(timeInterval:invocation:repeats:)")
    }

    public convenience init(timeInterval interval: TimeInterval, repeats: Bool, block: @escaping @Sendable (Timer) -> Void) {
        self.init(fireTime: Timer.fireTime(after: interval), interval: interval, repeats: repeats, block: block)
    }

    public convenience init(timeInterval ti: TimeInterval, target aTarget: Any, selector aSelector: Selector, userInfo: Any?, repeats yesOrNo: Bool) {
        self.init(fireAt: Date(timeIntervalSinceReferenceDate: Timer.fireTime(after: ti)), interval: ti, target: aTarget, selector: aSelector,
                  userInfo: userInfo, repeats: yesOrNo)
    }

    public convenience init(fire date: Date, interval: TimeInterval, repeats: Bool, block: @escaping @Sendable (Timer) -> Void) {
        self.init(fireTime: date.timeIntervalSinceReferenceDate, interval: interval, repeats: repeats, block: block)
    }

    public init(fireAt date: Date, interval ti: TimeInterval, target t: Any, selector s: Selector, userInfo ui: Any?, repeats rep: Bool) {
        valid = true
        repeats = rep
        interval = Timer.kept(ti, repeats: rep)
        (nextFireDate, fireNanoseconds) = Timer.schedule(for: date.timeIntervalSinceReferenceDate)
        target = t
        selector = s
        info = ui
        super.init()
    }

    internal init(fireTime: TimeInterval, interval ti: TimeInterval, repeats rep: Bool, block body: @escaping @Sendable (Timer) -> Void) {
        valid = true
        repeats = rep
        interval = Timer.kept(ti, repeats: rep)
        (nextFireDate, fireNanoseconds) = Timer.schedule(for: fireTime)
        block = body
        super.init()
    }

    /// A timer that was made with nothing to do, as the initializer inherited from NSObject
    /// makes one: it is not valid.
    public override init() {
        valid = false
        repeats = false
        interval = 0
        nextFireDate = 0
        fireNanoseconds = 0
        super.init()
    }

    @objc
    open func fire() {
        RunLoopLock.lock()
        let fires = valid
        RunLoopLock.unlock()
        guard fires else {
            return
        }
        callOut()
        if !repeats {
            invalidateNow()
        }
    }

    @objc
    open func invalidate() {
        invalidateNow()
    }

    @objc
    open var isValid: Bool {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        return valid
    }

    open var fireDate: Date {
        get {
            RunLoopLock.lock()
            defer { RunLoopLock.unlock() }
            return Date(timeIntervalSinceReferenceDate: valid ? nextFireDate : 0)
        }
        set {
            RunLoopLock.lock()
            defer { RunLoopLock.unlock() }
            guard valid else {
                return
            }
            (nextFireDate, fireNanoseconds) = Timer.schedule(for: newValue.timeIntervalSinceReferenceDate)
            loop?.reposition(self)
        }
    }

    @objc
    open var timeInterval: TimeInterval { interval }

    @objc
    open var userInfo: Any? {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        return info
    }

    @objc
    open var tolerance: TimeInterval {
        get {
            RunLoopLock.lock()
            defer { RunLoopLock.unlock() }
            return allowance
        }
        set {
            RunLoopLock.lock()
            defer { RunLoopLock.unlock() }
            // A repeating timer's tolerance is at most half its interval; a timer that does not
            // repeat has none below zero.
            let most = interval / 2
            allowance = interval > 0 ? (newValue < most ? newValue : most) : (newValue < 0 ? 0 : newValue)
        }
    }

    // MARK: - What the loop uses

    /// The interval a timer keeps: none unless it repeats, and 0.0001 seconds in place of an
    /// interval that is zero or less.
    private static func kept(_ interval: TimeInterval, repeats: Bool) -> TimeInterval {
        guard repeats else {
            return 0
        }
        return interval <= 0 ? 0.0001 : interval
    }

    /// The first fire time of a timer made from an interval now.
    private static func fireTime(after interval: TimeInterval) -> TimeInterval {
        RunLoopClock.now().seconds + (interval <= 0 ? 0.0001 : interval)
    }

    /// What a timer keeps of a fire date given now: the date, no later than the latest a timer
    /// keeps, and the time it is due at, no earlier than now and no further ahead than a timer
    /// is waited for.
    private static func schedule(for date: TimeInterval) -> (TimeInterval, Int64) {
        let now = RunLoopClock.now()
        let kept = RunLoopClock.dateLimit < date ? RunLoopClock.dateLimit : date
        return (kept, RunLoopClock.nanoseconds(kept - now.seconds, after: now))
    }

    /// Moves a repeating timer that fired for the time `scheduled` to the next point of its
    /// schedule that lies in the future.
    internal func schedule(after scheduled: Int64) {
        let now = RunLoopClock.now()
        let step = max(RunLoopClock.nanoseconds(interval, after: now) - now.nanoseconds, 1)
        var next = scheduled
        if next <= now.nanoseconds {
            next += ((now.nanoseconds - scheduled) / step + 1) * step
        }
        fireNanoseconds = next
        nextFireDate = now.seconds + TimeInterval(next - now.nanoseconds) / 1.0e9
    }

    /// Sends the timer's message: its block is called, or its selector is sent to its target,
    /// with the timer. A timer that is not valid has neither.
    internal func callOut() {
        RunLoopLock.lock()
        let body = block
        let receiver = target
        let message = selector
        RunLoopLock.unlock()
        if let body {
            body(self)
        } else if let receiver, let message {
            _ = (receiver as AnyObject).perform(message, with: self)
        }
    }

    internal func invalidateNow() {
        RunLoopLock.lock()
        guard valid else {
            RunLoopLock.unlock()
            return
        }
        valid = false
        loop?.remove(self)
        loop = nil
        modeNames = []
        let dropped = (block, target, info)
        block = nil
        target = nil
        info = nil
        RunLoopLock.unlock()
        withExtendedLifetime(dropped) {}
    }
}
