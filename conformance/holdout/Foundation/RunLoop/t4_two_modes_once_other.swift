// SPDX-License-Identifier: Apache-2.0
// T4 with other inputs: a due nonrepeating timer added to modes X and Y fires once in all, with Y
// run first: the firings after a run of Y and after a run of X.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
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

func probe_Foundation_RunLoop_t4_two_modes_once_other(_ r: Recorder) {
    let x = RunLoop.Mode("probe.RunLoop.t4_two_modes_once_other.X")
    let y = RunLoop.Mode("probe.RunLoop.t4_two_modes_once_other.Y")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 800), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: x)
    RunLoop.current.add(timer, forMode: y)
    spin(y, seconds: 0.3) { log.fired > 0 }
    r.record("after_run_of_Y", log.fired)
    spin(x, seconds: 0.08) { false }
    r.record("after_run_of_X", log.fired)
    timer.invalidate()
}
