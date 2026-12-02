// SPDX-License-Identifier: Apache-2.0
// T3 with other inputs: a due timer made with a selector, added to mode X, does not fire in a run of
// mode Y and fires in a later run of X.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var fired = 0
    @objc func fired(_ timer: Timer) { fired += 1 }
}

private func spin(_ mode: RunLoop.Mode, seconds: TimeInterval, until done: () -> Bool) {
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(seconds)
    while !done() && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    keep.invalidate()
}

func probe_Foundation_RunLoop_t3_other_mode_not_fired_other(_ r: Recorder) {
    let x = RunLoop.Mode("probe.RunLoop.t3_other_mode_not_fired_other.X")
    let y = RunLoop.Mode("probe.RunLoop.t3_other_mode_not_fired_other.Y")
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 1500), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    RunLoop.current.add(timer, forMode: x)
    spin(y, seconds: 0.08) { false }
    r.record("after_run_of_Y", target.fired)
    spin(x, seconds: 0.3) { target.fired > 0 }
    r.record("after_run_of_X", target.fired)
    timer.invalidate()
}
