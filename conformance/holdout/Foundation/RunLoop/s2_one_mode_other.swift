// SPDX-License-Identifier: Apache-2.0
// S2 with other inputs: a message scheduled for one mode of the probe's own is not sent in a run of
// the default mode and is sent in a run of that mode.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s2_one_mode_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s2_one_mode_other.Z")
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 2, modes: [mode])
    ProbeRunLoop.run(for: 0.05)
    r.record("after_other_mode", target.calls)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while target.calls == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("after_its_mode", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
