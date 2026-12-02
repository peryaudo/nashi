// SPDX-License-Identifier: Apache-2.0
// S2: a message scheduled for one mode of the probe's own is not sent in a run of another mode of
// its own and is sent in a run of that mode.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

private func spin(_ mode: RunLoop.Mode, seconds: TimeInterval, until done: () -> Bool) {
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(seconds)
    while !done() && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    keep.invalidate()
}

func probe_Foundation_RunLoop_s2_one_mode(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.s2_one_mode.A")
    let b = RunLoop.Mode("probe.RunLoop.s2_one_mode.B")
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 0, modes: [a])
    spin(b, seconds: 0.05) { false }
    r.record("after_other_mode", target.calls)
    spin(a, seconds: 0.3) { target.calls > 0 }
    r.record("after_its_mode", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
}
