// SPDX-License-Identifier: Apache-2.0
// T2: limitDate(forMode:) for a mode with one nonrepeating timer that is due: nil or not after the
// call that may fire it, and after one more call.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_t2_limitDate_due_nonrepeating(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t2_limitDate_due_nonrepeating.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    r.record("first_is_nil", RunLoop.current.limitDate(forMode: mode) == nil)
    r.record("second_is_nil", RunLoop.current.limitDate(forMode: mode) == nil)
    timer.invalidate()
}
