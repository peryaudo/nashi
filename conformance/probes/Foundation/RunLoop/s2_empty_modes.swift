// SPDX-License-Identifier: Apache-2.0
// S2: a message scheduled for an empty array of modes: whether it is sent in a run of the default
// mode or of a mode of the probe's own.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s2_empty_modes(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s2_empty_modes.A")
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 0, modes: [])
    r.record("scheduled", true)
    ProbeRunLoop.run(for: 0.05)
    r.record("after_default_mode", target.calls)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.05)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("after_own_mode", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
