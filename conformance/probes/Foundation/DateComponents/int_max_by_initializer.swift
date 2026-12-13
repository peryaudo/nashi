// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_int_max_by_initializer(_ r: Recorder) {
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    let c = DateComponents(era: Int.max, year: Int.max, month: Int.max, day: Int.max, hour: Int.max, minute: Int.max, second: Int.max, nanosecond: Int.max, weekday: Int.max, weekdayOrdinal: Int.max, quarter: Int.max, weekOfMonth: Int.max, weekOfYear: Int.max, yearForWeekOfYear: Int.max)
    r.record("fields", show(c))
    r.record("equalsEmpty", c == DateComponents())
}
