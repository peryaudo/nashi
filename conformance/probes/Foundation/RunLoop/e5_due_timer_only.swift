// SPDX-License-Identifier: Apache-2.0
// E5: a mode holding one nonrepeating timer that is due, run with a limit 0.4 seconds ahead: the
// result, the firings, and (margin) whether the call came back before the limit.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_e5_due_timer_only(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e5_due_timer_only.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    let limit = Date().addingTimeInterval(0.4)
    let result = RunLoop.current.run(mode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("result", result)
    r.record("fired", log.fired)
    timer.invalidate()
}
