// SPDX-License-Identifier: Apache-2.0
// E9 with other inputs: a mode whose only timer, nonrepeating and made with a selector, fired in an
// earlier run: the result of a second run with a limit 0.05 seconds ahead.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var fired = 0
    @objc func fired(_ timer: Timer) { fired += 1 }
}

func probe_Foundation_RunLoop_e9_after_fired_timer_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e9_after_fired_timer_other.Z")
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 700), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    RunLoop.current.add(timer, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while target.fired == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("fired", target.fired)
    r.record("second_run", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    timer.invalidate()
}
