// SPDX-License-Identifier: Apache-2.0
// F7 with other inputs: fireDate of a nonrepeating timer made with a selector and the past constant
// 2000.5, inside its method and after it fired: equal to the date, later than it, later than the
// clock read before the run.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var inside: Date?
    @objc func fired(_ timer: Timer) { inside = timer.fireDate }
}

func probe_Foundation_RunLoop_f7_fire_date_after_fired_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f7_fire_date_after_fired_other.Z")
    let date = Date(timeIntervalSinceReferenceDate: 2000.5)
    let target = Target()
    let timer = Timer(fireAt: date, interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    RunLoop.current.add(timer, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let before = Date()
    let end = Date().addingTimeInterval(0.3)
    while target.inside == nil && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    let after = timer.fireDate
    r.record("fired", target.inside != nil)
    r.record("inside_equal", target.inside == date)
    r.record("inside_later_than_date", target.inside.map { $0 > date } ?? false)
    r.record("inside_later_than_clock", target.inside.map { $0 > before } ?? false)
    r.record("after_equal", after == date)
    r.record("after_later_than_date", after > date)
    r.record("after_later_than_clock", after > before)
    timer.invalidate()
    keep.invalidate()
}
