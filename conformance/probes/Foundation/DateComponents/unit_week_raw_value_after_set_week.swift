// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_unit_week_raw_value_after_set_week(_ r: Recorder) {
    let n = NSDateComponents()
    n.setWeek(5)
    r.record("week", n.week())
    r.record("rawWeekUnit", n.value(forComponent: NSCalendar.Unit(rawValue: 1 << 8)))
}
