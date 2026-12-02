// SPDX-License-Identifier: Apache-2.0
// B3: a block queued with perform(inModes:block:) for one mode of the probe's own does not run in a
// run of the default mode or of another mode of the probe's own, and runs in a run of its mode.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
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

func probe_Foundation_RunLoop_b3_inModes_one_mode(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.b3_inModes_one_mode.A")
    let b = RunLoop.Mode("probe.RunLoop.b3_inModes_one_mode.B")
    let log = Log()
    RunLoop.current.perform(inModes: [a]) { log.calls += 1 }
    ProbeRunLoop.run(for: 0.05)
    r.record("after_default", log.calls)
    spin(b, seconds: 0.05) { false }
    r.record("after_other_own_mode", log.calls)
    spin(a, seconds: 0.3) { log.calls > 0 }
    r.record("after_its_mode", log.calls)
}
