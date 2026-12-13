// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_fresh_value_every_field_nil(_ r: Recorder) {
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    let c = DateComponents()
    r.record("fields", show(c))
    r.record("calendar", c.calendar == nil)
    r.record("timeZone", c.timeZone == nil)
    r.record("isLeapMonth", c.isLeapMonth)
    r.record("isRepeatedDay", c.isRepeatedDay)
}
