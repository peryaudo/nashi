// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_property_set_each_field(_ r: Recorder) {
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    var c = DateComponents()
    c.era = 1; c.year = 2; c.month = 3; c.day = 4; c.hour = 5; c.minute = 6; c.second = 7
    c.nanosecond = 8; c.weekday = 9; c.weekdayOrdinal = 10; c.quarter = 11; c.weekOfMonth = 12
    c.weekOfYear = 13; c.yearForWeekOfYear = 14; c.dayOfYear = 15
    r.record("fields", show(c))
}
