// SPDX-License-Identifier: Apache-2.0
// B3: a block queued with perform(inModes:block:) for two modes of the probe's own runs once in all:
// the calls after a run of the first and after a run of the second.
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

func probe_Foundation_RunLoop_b3_inModes_two_modes_once(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.b3_inModes_two_modes_once.A")
    let b = RunLoop.Mode("probe.RunLoop.b3_inModes_two_modes_once.B")
    let log = Log()
    RunLoop.current.perform(inModes: [a, b]) { log.calls += 1 }
    spin(b, seconds: 0.3) { log.calls > 0 }
    r.record("after_second_listed", log.calls)
    spin(a, seconds: 0.05) { false }
    r.record("after_first_listed", log.calls)
}
