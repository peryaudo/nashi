// SPDX-License-Identifier: Apache-2.0
// F10: a scheduled nonrepeating timer that is due, its fireDate set to a far-future constant before
// any run: no firing in a run of 0.1 seconds, and still valid.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_f10_set_fire_date_postpone(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f10_set_fire_date_postpone.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    timer.fireDate = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let end = Date().addingTimeInterval(0.1)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: end)
    }
    r.record("fired", log.fired)
    r.record("isValid", timer.isValid)
    timer.invalidate()
}
