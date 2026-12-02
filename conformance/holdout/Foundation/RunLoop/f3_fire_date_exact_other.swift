// SPDX-License-Identifier: Apache-2.0
// F3 with other constants: whether fireDate of a new timer equals the constant date it was made
// with; when not equal, whether the difference is under a millisecond.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f3_fire_date_exact_other(_ r: Recorder) {
    let target = Target()
    for (key, seconds) in [("whole", 3_200_000_000.0), ("fraction", 3_200_000_000.5), ("small_fraction", 3_200_000_000.000123)] {
        let date = Date(timeIntervalSinceReferenceDate: seconds)
        let timer = Timer(fireAt: date, interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
        r.record(key + "_equal", timer.fireDate == date)
        r.record(key + "_within_1ms", abs(timer.fireDate.timeIntervalSince(date)) < 0.001)
        timer.invalidate()
    }
}
