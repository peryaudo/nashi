// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_int_max_minus_one_by_property(_ r: Recorder) {
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    var c = DateComponents()
    let v = Int.max - 1
    c.era = v; c.year = v; c.month = v; c.day = v; c.hour = v; c.minute = v; c.second = v
    c.nanosecond = v; c.weekday = v; c.weekdayOrdinal = v; c.quarter = v; c.weekOfMonth = v
    c.weekOfYear = v; c.yearForWeekOfYear = v; c.dayOfYear = v
    r.record("fields", show(c))
}
