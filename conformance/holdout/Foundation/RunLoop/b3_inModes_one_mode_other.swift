// SPDX-License-Identifier: Apache-2.0
// B3 with other inputs: a block queued with perform(inModes:block:) for one mode of the probe's own,
// with two other modes of its own run first: it runs only in the run of its mode.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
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

func probe_Foundation_RunLoop_b3_inModes_one_mode_other(_ r: Recorder) {
    let x = RunLoop.Mode("probe.RunLoop.b3_inModes_one_mode_other.X")
    let y = RunLoop.Mode("probe.RunLoop.b3_inModes_one_mode_other.Y")
    let z = RunLoop.Mode("probe.RunLoop.b3_inModes_one_mode_other.Z")
    let log = Log()
    RunLoop.current.perform(inModes: [z]) { log.calls += 1 }
    spin(x, seconds: 0.04) { false }
    spin(y, seconds: 0.04) { false }
    r.record("after_other_own_modes", log.calls)
    ProbeRunLoop.run(for: 0.04)
    r.record("after_default", log.calls)
    spin(z, seconds: 0.3) { log.calls > 0 }
    r.record("after_its_mode", log.calls)
}
