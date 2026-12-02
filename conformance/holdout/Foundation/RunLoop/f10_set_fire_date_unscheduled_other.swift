// SPDX-License-Identifier: Apache-2.0
// F10 with other inputs: fireDate set twice on a nonrepeating timer in no loop made with a selector
// reads back as the last constant set.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f10_set_fire_date_unscheduled_other(_ r: Recorder) {
    let target = Target()
    let timer = Timer(timeInterval: 30, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    timer.fireDate = Date(timeIntervalSinceReferenceDate: 3_700_000_000)
    let date = Date(timeIntervalSinceReferenceDate: 2_500_000_000.75)
    timer.fireDate = date
    r.record("equal", timer.fireDate == date)
    r.record("seconds", timer.fireDate.timeIntervalSinceReferenceDate)
    timer.invalidate()
}
