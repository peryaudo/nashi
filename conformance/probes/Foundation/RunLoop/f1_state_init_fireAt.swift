// SPDX-License-Identifier: Apache-2.0
// F1: the state of timers in no loop made with
// init(fireAt:interval:target:selector:userInfo:repeats:) and the interval 5, with an object as
// the user info and with nil.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f1_state_init_fireAt(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let target = Target()
    let info = NSObject()
    let repeating = Timer(fireAt: date, interval: 5, target: target, selector: #selector(Target.fired(_:)), userInfo: info, repeats: true)
    let once = Timer(fireAt: date, interval: 5, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    r.record("isValid", [repeating.isValid, once.isValid])
    r.record("timeInterval", [repeating.timeInterval, once.timeInterval])
    r.record("tolerance", [repeating.tolerance, once.tolerance])
    r.record("userInfo_identical", (repeating.userInfo as AnyObject?) === info)
    r.record("userInfo_nil_given_is_nil", once.userInfo == nil)
    repeating.invalidate()
    once.invalidate()
}
