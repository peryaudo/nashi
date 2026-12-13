// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_int_max_by_property(_ r: Recorder) {
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    var c = DateComponents()
    c.era = Int.max; c.year = Int.max; c.month = Int.max; c.day = Int.max; c.hour = Int.max
    c.minute = Int.max; c.second = Int.max; c.nanosecond = Int.max; c.weekday = Int.max
    c.weekdayOrdinal = Int.max; c.quarter = Int.max; c.weekOfMonth = Int.max; c.weekOfYear = Int.max
    c.yearForWeekOfYear = Int.max; c.dayOfYear = Int.max
    r.record("fields", show(c))
}
