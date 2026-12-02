// SPDX-License-Identifier: Apache-2.0
// V3 with other inputs: fire() on a scheduled nonrepeating timer made with a selector and due 0.03
// seconds later: one call, invalid after, and no second call in a run of 0.12 seconds.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func fired(_ timer: Timer) { calls += 1 }
}

func probe_Foundation_RunLoop_v3_fire_scheduled_not_due_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v3_fire_scheduled_not_due_other.Z")
    let target = Target()
    let timer = Timer(fireAt: Date().addingTimeInterval(0.03), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    RunLoop.current.add(timer, forMode: mode)
    timer.fire()
    r.record("calls_after_fire", target.calls)
    r.record("isValid_after_fire", timer.isValid)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.12)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: end)
    }
    r.record("calls_after_run", target.calls)
    timer.invalidate()
    keep.invalidate()
}
