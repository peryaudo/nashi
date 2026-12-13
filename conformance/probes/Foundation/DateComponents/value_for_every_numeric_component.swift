// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_value_for_every_numeric_component(_ r: Recorder) {
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    let c = DateComponents(era: 1, year: 2, month: 3, day: 4, hour: 5, minute: 6, second: 7, nanosecond: 8, weekday: 9, weekdayOrdinal: 10, quarter: 11, weekOfMonth: 12, weekOfYear: 13, yearForWeekOfYear: 14)
    var d = c
    d.dayOfYear = 15
    let comps: [Calendar.Component] = [.era, .year, .month, .day, .hour, .minute, .second, .nanosecond, .weekday, .weekdayOrdinal, .quarter, .weekOfMonth, .weekOfYear, .yearForWeekOfYear, .dayOfYear]
    r.record("values", comps.map { d.value(for: $0).map { String($0) } ?? "nil" }.joined(separator: ","))
}
