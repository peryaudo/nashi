// SPDX-License-Identifier: Apache-2.0
// E12 (E5): acceptInput(forMode:before:) on a mode holding only a nonrepeating timer that is due,
// limit 0.4 seconds ahead: the firings and (margin) whether the call came back before the limit.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_e12_accept_input_due_timer(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e12_accept_input_due_timer.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    let limit = Date().addingTimeInterval(0.4)
    RunLoop.current.acceptInput(forMode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("fired", log.fired)
    timer.invalidate()
}
