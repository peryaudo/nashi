// SPDX-License-Identifier: Apache-2.0
// F8 with other inputs: fireDate of a repeating timer made with a selector and the constant
// 3e9 + 0.25, invalidated before it ever fired.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f8_fire_date_invalidated_unfired_other(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 3_000_000_000.25)
    let target = Target()
    let timer = Timer(fireAt: date, interval: 9, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    timer.invalidate()
    r.record("equal", timer.fireDate == date)
    r.record("within_1ms", abs(timer.fireDate.timeIntervalSince(date)) < 0.001)
}
