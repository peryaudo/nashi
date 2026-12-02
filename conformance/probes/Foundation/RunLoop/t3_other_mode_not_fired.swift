// SPDX-License-Identifier: Apache-2.0
// T3: a due timer added to mode A does not fire in a run of mode B and fires in a later run of A.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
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

func probe_Foundation_RunLoop_t3_other_mode_not_fired(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.t3_other_mode_not_fired.A")
    let b = RunLoop.Mode("probe.RunLoop.t3_other_mode_not_fired.B")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: a)
    spin(b, seconds: 0.05) { false }
    r.record("after_run_of_B", log.fired)
    spin(a, seconds: 0.3) { log.fired > 0 }
    r.record("after_run_of_A", log.fired)
    timer.invalidate()
}
