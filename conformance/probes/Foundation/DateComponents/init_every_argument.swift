// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_init_every_argument(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    let tz = TimeZone(identifier: "Asia/Tokyo")!
    let c = DateComponents(calendar: cal, timeZone: tz, era: 1, year: 2024, month: 3, day: 10, hour: 4, minute: 5, second: 6, nanosecond: 7, weekday: 1, weekdayOrdinal: 2, quarter: 1, weekOfMonth: 3, weekOfYear: 11, yearForWeekOfYear: 2024)
    r.record("fields", show(c))
    r.record("timeZone", c.timeZone?.identifier)
    r.record("calendarTimeZone", c.calendar?.timeZone.identifier)
    r.record("isLeapMonth", c.isLeapMonth)
}
