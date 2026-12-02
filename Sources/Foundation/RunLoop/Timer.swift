// SPDX-License-Identifier: Apache-2.0
// The timer class, declared from https://developer.apple.com/documentation/foundation/timer and
// the pages of its members (docs/spec/Foundation/RunLoop.md). The selectors are those of the
// Objective-C side of the same pages; a member whose signature names Date has none yet, since
// the type converts to no Objective-C class, and the two initializers that Objective-C spells as
// class methods have none because an initializer cannot carry such a selector. A result may be
// discarded, as the result of every method that Swift imports from Objective-C may.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSTimer)
open class Timer: NSObject {
    @objc(scheduledTimerWithTimeInterval:repeats:block:)
    @discardableResult
    open class func scheduledTimer(withTimeInterval interval: TimeInterval, repeats: Bool, block: @escaping @Sendable (Timer) -> Void) -> Timer {
        nashiUnimplemented("Timer.scheduledTimer(withTimeInterval:repeats:block:)")
    }

    @objc(scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:)
    @discardableResult
    open class func scheduledTimer(timeInterval ti: TimeInterval, target aTarget: Any, selector aSelector: Selector, userInfo: Any?, repeats yesOrNo: Bool) -> Timer {
        nashiUnimplemented("Timer.scheduledTimer(timeInterval:target:selector:userInfo:repeats:)")
    }

    public convenience init(timeInterval interval: TimeInterval, repeats: Bool, block: @escaping @Sendable (Timer) -> Void) {
        nashiUnimplemented("Timer.init(timeInterval:repeats:block:)")
    }

    public convenience init(timeInterval ti: TimeInterval, target aTarget: Any, selector aSelector: Selector, userInfo: Any?, repeats yesOrNo: Bool) {
        nashiUnimplemented("Timer.init(timeInterval:target:selector:userInfo:repeats:)")
    }

    public convenience init(fire date: Date, interval: TimeInterval, repeats: Bool, block: @escaping @Sendable (Timer) -> Void) {
        nashiUnimplemented("Timer.init(fire:interval:repeats:block:)")
    }

    public init(fireAt date: Date, interval ti: TimeInterval, target t: Any, selector s: Selector, userInfo ui: Any?, repeats rep: Bool) {
        nashiUnimplemented("Timer.init(fireAt:interval:target:selector:userInfo:repeats:)")
    }

    @objc
    open func fire() {
        nashiUnimplemented("Timer.fire()")
    }

    @objc
    open func invalidate() {
        nashiUnimplemented("Timer.invalidate()")
    }

    @objc
    open var isValid: Bool { nashiUnimplemented("Timer.isValid") }

    open var fireDate: Date {
        get { nashiUnimplemented("Timer.fireDate") }
        set { nashiUnimplemented("Timer.fireDate") }
    }

    @objc
    open var timeInterval: TimeInterval { nashiUnimplemented("Timer.timeInterval") }

    @objc
    open var userInfo: Any? { nashiUnimplemented("Timer.userInfo") }

    @objc
    open var tolerance: TimeInterval {
        get { nashiUnimplemented("Timer.tolerance") }
        set { nashiUnimplemented("Timer.tolerance") }
    }
}
