// SPDX-License-Identifier: Apache-2.0
// V1 with other inputs: fire() on a repeating timer in no loop made with a selector: the calls when
// fire() returns and isValid then; the calls after a second and a third fire().
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func fired(_ timer: Timer) { calls += 1 }
}

func probe_Foundation_RunLoop_v1_fire_unscheduled_repeating_other(_ r: Recorder) {
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 3_400_000_000), interval: 12, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    timer.fire()
    r.record("calls_after_first", target.calls)
    r.record("isValid_after_first", timer.isValid)
    timer.fire()
    r.record("calls_after_second", target.calls)
    timer.fire()
    r.record("calls_after_third", target.calls)
    timer.invalidate()
}
