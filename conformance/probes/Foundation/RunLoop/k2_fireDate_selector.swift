// SPDX-License-Identifier: Apache-2.0
// K2: whether `Timer(fireDate:interval:target:selector:userInfo:repeats:)` builds, and the state of
// the timer it gives (the records of F1 and F3).
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_k2_fireDate_selector(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let target = Target()
    let info = NSObject()
    let repeating = Timer(fireDate: date, interval: 5, target: target, selector: #selector(Target.fired(_:)), userInfo: info, repeats: true)
    let once = Timer(fireDate: date, interval: 5, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    r.record("isValid", repeating.isValid)
    r.record("timeInterval_repeating", repeating.timeInterval)
    r.record("timeInterval_nonrepeating", once.timeInterval)
    r.record("tolerance", repeating.tolerance)
    r.record("userInfo_identical", (repeating.userInfo as AnyObject?) === info)
    r.record("userInfo_nil_given_is_nil", once.userInfo == nil)
    r.record("fireDate_equal", repeating.fireDate == date)
    repeating.invalidate()
    once.invalidate()
}
