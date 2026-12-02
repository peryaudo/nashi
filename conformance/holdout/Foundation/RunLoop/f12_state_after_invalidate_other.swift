// SPDX-License-Identifier: Apache-2.0
// F12 with other inputs: timeInterval, tolerance, and isValid of a repeating timer made with a
// selector, the interval 2.5, and the tolerance 1, after invalidate().
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f12_state_after_invalidate_other(_ r: Recorder) {
    let target = Target()
    let timer = Timer(timeInterval: 2.5, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    timer.tolerance = 1
    timer.invalidate()
    r.record("timeInterval", timer.timeInterval)
    r.record("tolerance", timer.tolerance)
    r.record("isValid", timer.isValid)
}
