// SPDX-License-Identifier: Apache-2.0
// V8: the target of a nonrepeating timer that fired in a run (invalid by itself), after the probe
// dropped its reference to the target; the probe keeps the timer.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func fired(_ timer: Timer) { calls += 1 }
}

func probe_Foundation_RunLoop_v8_target_after_fired(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v8_target_after_fired.A")
    weak var weakTarget: Target?
    var timer: Timer?
    autoreleasepool {
        let target = Target()
        weakTarget = target
        let made = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 0), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
        timer = made
        RunLoop.current.add(made, forMode: mode)
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    autoreleasepool {
        let end = Date().addingTimeInterval(0.3)
        while (weakTarget?.calls ?? 1) == 0 && Date() < end {
            _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
        }
    }
    r.record("timer_valid", timer?.isValid ?? true)
    r.record("target_alive", weakTarget != nil)
    timer?.invalidate()
    keep.invalidate()
}
