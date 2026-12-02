// SPDX-License-Identifier: Apache-2.0
// S2: a message scheduled for two modes of the probe's own is sent once in all: the calls after a
// run of each.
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

func probe_Foundation_RunLoop_s2_two_modes_once(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.s2_two_modes_once.A")
    let b = RunLoop.Mode("probe.RunLoop.s2_two_modes_once.B")
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 0, modes: [a, b])
    spin(a, seconds: 0.3) { target.calls > 0 }
    r.record("after_first_mode", target.calls)
    spin(b, seconds: 0.05) { false }
    r.record("after_second_mode", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
}
