// SPDX-License-Identifier: Apache-2.0
// E9: a mode whose only timer is nonrepeating and fired in an earlier run: the result of a second
// run with a limit 0.05 seconds ahead.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_e9_after_fired_timer(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e9_after_fired_timer.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.fired == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("fired", log.fired)
    r.record("second_run", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    timer.invalidate()
}
