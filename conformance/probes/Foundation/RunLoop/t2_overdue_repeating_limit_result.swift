// SPDX-License-Identifier: Apache-2.0
// T2: the limit returned for a mode holding one overdue repeating timer.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_t2_overdue_repeating_limit_result(_ r: Recorder) {
    let loop = RunLoop.current
    let mode = RunLoop.Mode("probe.RunLoop.t2_overdue_repeating_limit_result.A")
    let log = Log()
    let due = Date(timeIntervalSinceReferenceDate: 125)
    let timer = Timer(fire: due, interval: 1000, repeats: true) { _ in log.fired += 1 }
    defer { timer.invalidate() }
    loop.add(timer, forMode: mode)

    // Let the deadline become overdue without processing the mode under test.
    let waitingMode = RunLoop.Mode("probe.RunLoop.t2_overdue_repeating_limit_result.B")
    let port = Port()
    loop.add(port, forMode: waitingMode)
    let deadline = Date().addingTimeInterval(0.03)
    _ = loop.run(mode: waitingMode, before: deadline)
    loop.remove(port, forMode: waitingMode)

    let before = Date()
    let limit = loop.limitDate(forMode: mode)
    let next = timer.fireDate
    r.record("is_nil", limit == nil)
    r.record("is_original_date", limit == due)
    r.record("matches_current_fire_date", limit.map { abs($0.timeIntervalSince(next)) < 0.01 } ?? false)
    r.record("later_than_pass_start", limit.map { $0 > before } ?? false)
    r.record("fired", log.fired)
}
