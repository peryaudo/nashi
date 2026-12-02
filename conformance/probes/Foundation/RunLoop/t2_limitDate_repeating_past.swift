// SPDX-License-Identifier: Apache-2.0
// T2: limitDate(forMode:) for a mode with one repeating timer whose first date is a past constant
// and whose interval is 1000 seconds: nil or not, later than now or not, and the firings after.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_t2_limitDate_repeating_past(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t2_limitDate_repeating_past.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 1000, repeats: true) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    let before = Date()
    let limit = RunLoop.current.limitDate(forMode: mode)
    r.record("is_nil", limit == nil)
    r.record("later_than_now", limit.map { $0 > before } ?? false)
    r.record("fired", log.fired)
    timer.invalidate()
}
