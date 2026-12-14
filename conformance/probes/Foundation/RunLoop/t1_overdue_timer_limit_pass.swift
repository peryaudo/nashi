// SPDX-License-Identifier: Apache-2.0
// T1: the firing count after each zero-wait pass.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_t1_overdue_timer_limit_pass(_ r: Recorder) {
    let loop = RunLoop.current
    let mode = RunLoop.Mode("probe.RunLoop.t1_overdue_timer_limit_pass.A")
    let log = Log()
    let due = Date(timeIntervalSinceReferenceDate: 125)
    let timer = Timer(fire: due, interval: 0, repeats: false) { _ in log.fired += 1 }
    defer { timer.invalidate() }
    loop.add(timer, forMode: mode)

    // Let the deadline become overdue without processing the mode under test.
    let waitingMode = RunLoop.Mode("probe.RunLoop.t1_overdue_timer_limit_pass.B")
    let port = Port()
    loop.add(port, forMode: waitingMode)
    let deadline = Date().addingTimeInterval(0.03)
    _ = loop.run(mode: waitingMode, before: deadline)
    loop.remove(port, forMode: waitingMode)

    _ = loop.limitDate(forMode: mode)
    r.record("after_first", log.fired)
    _ = loop.limitDate(forMode: mode)
    r.record("after_second", log.fired)
}
