// SPDX-License-Identifier: Apache-2.0
// E6: a mode holding a nonrepeating timer that is due and a second that is never due, run with a
// limit 0.4 seconds ahead: the result and (margin) whether the call came back before the limit.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_e6_due_timer_with_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e6_due_timer_with_other.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    let other = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    RunLoop.current.add(other, forMode: mode)
    let limit = Date().addingTimeInterval(0.4)
    let result = RunLoop.current.run(mode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("result", result)
    r.record("fired", log.fired)
    timer.invalidate()
    other.invalidate()
}
