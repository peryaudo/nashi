// SPDX-License-Identifier: Apache-2.0
// F1: the state of timers in no loop made with init(timeInterval:target:selector:userInfo:repeats:)
// and the interval 5, with an object as the user info and with nil.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f1_state_init_selector(_ r: Recorder) {
    let target = Target()
    let info = NSObject()
    let repeating = Timer(timeInterval: 5, target: target, selector: #selector(Target.fired(_:)), userInfo: info, repeats: true)
    let once = Timer(timeInterval: 5, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    r.record("isValid", [repeating.isValid, once.isValid])
    r.record("timeInterval", [repeating.timeInterval, once.timeInterval])
    r.record("tolerance", [repeating.tolerance, once.tolerance])
    r.record("userInfo_identical", (repeating.userInfo as AnyObject?) === info)
    r.record("userInfo_nil_given_is_nil", once.userInfo == nil)
    repeating.invalidate()
    once.invalidate()
}
