// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_bridge_single_field_to_object(_ r: Recorder) {
    func showN(_ c: NSDateComponents) -> String {
        let f: [Int] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { String($0) }.joined(separator: ",")
    }
    var a = DateComponents(); a.year = 2024
    var b = DateComponents(); b.hour = 7
    var c = DateComponents(); c.dayOfYear = 60
    r.record("year", showN(a as NSDateComponents))
    r.record("hour", showN(b as NSDateComponents))
    r.record("dayOfYear", showN(c as NSDateComponents))
}
