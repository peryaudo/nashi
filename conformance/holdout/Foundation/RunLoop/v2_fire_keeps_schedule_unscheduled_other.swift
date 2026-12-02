// SPDX-License-Identifier: Apache-2.0
// V2 with other inputs: fire() on a repeating timer in no loop made with a selector and a far-future
// constant date with a fraction leaves fireDate as it was.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_v2_fire_keeps_schedule_unscheduled_other(_ r: Recorder) {
    let target = Target()
    let date = Date(timeIntervalSinceReferenceDate: 3_300_000_000.5)
    let timer = Timer(fireAt: date, interval: 15, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    let before = timer.fireDate
    timer.fire()
    timer.fire()
    r.record("unchanged", timer.fireDate == before)
    r.record("equals_made_with", timer.fireDate == date)
    timer.invalidate()
}
