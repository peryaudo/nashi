// SPDX-License-Identifier: Apache-2.0
// F10: scheduled timers that are never due, their fireDate set to the distant past and to a past
// constant: each fires in the next run of its mode.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var distant = 0
    var constant = 0
}

func probe_Foundation_RunLoop_f10_set_fire_date_advance(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f10_set_fire_date_advance.A")
    let far = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let log = Log()
    let distant = Timer(fire: far, interval: 0, repeats: false) { _ in log.distant += 1 }
    let constant = Timer(fire: far, interval: 0, repeats: false) { _ in log.constant += 1 }
    let keep = Timer(fire: far, interval: 0, repeats: false) { _ in }
    RunLoop.current.add(distant, forMode: mode)
    RunLoop.current.add(constant, forMode: mode)
    RunLoop.current.add(keep, forMode: mode)
    distant.fireDate = Date.distantPast
    constant.fireDate = Date(timeIntervalSinceReferenceDate: 1000)
    let end = Date().addingTimeInterval(0.3)
    while (log.distant == 0 || log.constant == 0) && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("distant_past_fired", log.distant)
    r.record("past_constant_fired", log.constant)
    for t in [distant, constant, keep] { t.invalidate() }
}
