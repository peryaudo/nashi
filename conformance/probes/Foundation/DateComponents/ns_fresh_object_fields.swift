// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_fresh_object_fields(_ r: Recorder) {
    func showN(_ c: NSDateComponents) -> String {
        let f: [Int] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { String($0) }.joined(separator: ",")
    }
    let n = NSDateComponents()
    r.record("fields", showN(n))
    r.record("isLeapMonth", n.isLeapMonth)
    r.record("isRepeatedDay", n.isRepeatedDay)
    r.record("calendar", n.calendar == nil)
    r.record("timeZone", n.timeZone == nil)
    r.record("date", n.date == nil)
    r.record("week", n.week())
}
