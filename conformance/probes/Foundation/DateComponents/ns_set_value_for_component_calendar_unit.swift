// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_set_value_for_component_calendar_unit(_ r: Recorder) {
    func showN(_ c: NSDateComponents) -> String {
        let f: [Int] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { String($0) }.joined(separator: ",")
    }
    let n = NSDateComponents()
    n.year = 2024
    n.setValue(5, forComponent: .calendar)
    r.record("fields", showN(n))
    r.record("calendar", n.calendar == nil)
}
