// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_negative_one_by_set_value(_ r: Recorder) {
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    var c = DateComponents()
    for comp in [.era, .year, .month, .day, .hour, .minute, .second, .nanosecond, .weekday, .weekdayOrdinal, .quarter, .weekOfMonth, .weekOfYear, .yearForWeekOfYear, .dayOfYear] as [Calendar.Component] { c.setValue(-1, for: comp) }
    r.record("fields", show(c))
}
