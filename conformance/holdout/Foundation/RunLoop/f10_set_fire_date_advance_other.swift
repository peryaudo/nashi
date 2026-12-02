// SPDX-License-Identifier: Apache-2.0
// F10 with other inputs: a scheduled repeating timer made with a selector and never due, its
// fireDate set to the reference date: it fires in the next run of its mode.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var fired = 0
    @objc func fired(_ timer: Timer) { fired += 1 }
}

func probe_Foundation_RunLoop_f10_set_fire_date_advance_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f10_set_fire_date_advance_other.Z")
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 3_800_000_000), interval: 500, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    RunLoop.current.add(timer, forMode: mode)
    timer.fireDate = Date(timeIntervalSinceReferenceDate: 0)
    let end = Date().addingTimeInterval(0.3)
    while target.fired == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("past_constant_fired", target.fired)
    timer.invalidate()
}
