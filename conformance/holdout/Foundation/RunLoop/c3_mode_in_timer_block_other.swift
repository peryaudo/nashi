// SPDX-License-Identifier: Apache-2.0
// C3 with other inputs: currentMode inside the method of a repeating timer made with a target and a
// selector, fired in a run of a mode of the probe's own.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var seen: [String] = []
    @objc func fired(_ timer: Timer) {
        seen.append(RunLoop.current.currentMode?.rawValue ?? "nil")
        timer.invalidate()
    }
}

func probe_Foundation_RunLoop_c3_mode_in_timer_block_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.c3_mode_in_timer_block_other.Z")
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 200), interval: 1000, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    RunLoop.current.add(timer, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.5)
    while target.seen.isEmpty && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("seen", target.seen)
    timer.invalidate()
    keep.invalidate()
}
