// SPDX-License-Identifier: Apache-2.0
// F7: fireDate of a nonrepeating timer made with the past constant F, inside its block and after it
// fired: equal to F, later than F, later than the clock read before the run.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var inside: Date?
}

func probe_Foundation_RunLoop_f7_fire_date_after_fired(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f7_fire_date_after_fired.A")
    let date = Date(timeIntervalSinceReferenceDate: 1000)
    let log = Log()
    let timer = Timer(fire: date, interval: 0, repeats: false) { t in log.inside = t.fireDate }
    RunLoop.current.add(timer, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let before = Date()
    let end = Date().addingTimeInterval(0.3)
    while log.inside == nil && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    let after = timer.fireDate
    r.record("fired", log.inside != nil)
    r.record("inside_equal", log.inside == date)
    r.record("inside_later_than_date", log.inside.map { $0 > date } ?? false)
    r.record("inside_later_than_clock", log.inside.map { $0 > before } ?? false)
    r.record("after_equal", after == date)
    r.record("after_later_than_date", after > date)
    r.record("after_later_than_clock", after > before)
    timer.invalidate()
    keep.invalidate()
}
