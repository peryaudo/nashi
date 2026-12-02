// SPDX-License-Identifier: Apache-2.0
// F1 with other inputs: the state of timers in no loop made with
// init(fireAt:interval:target:selector:userInfo:repeats:) and the interval 2, with an object of the
// probe's own class as the user info and with nil.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

private final class Info: NSObject {}

func probe_Foundation_RunLoop_f1_state_init_fireAt_other(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 3_300_000_000)
    let target = Target()
    let info = Info()
    let repeating = Timer(fireAt: date, interval: 2, target: target, selector: #selector(Target.fired(_:)), userInfo: info, repeats: true)
    let once = Timer(fireAt: date, interval: 2, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    r.record("isValid", [repeating.isValid, once.isValid])
    r.record("timeInterval", [repeating.timeInterval, once.timeInterval])
    r.record("tolerance", [repeating.tolerance, once.tolerance])
    r.record("userInfo_identical", (repeating.userInfo as AnyObject?) === info)
    r.record("userInfo_nil_given_is_nil", once.userInfo == nil)
    repeating.invalidate()
    once.invalidate()
}
