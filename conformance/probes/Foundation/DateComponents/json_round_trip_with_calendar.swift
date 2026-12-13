// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_round_trip_with_calendar(_ r: Recorder) {
    var cal = Calendar.current
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.firstWeekday = 3
    let c = DateComponents(calendar: cal, timeZone: TimeZone(identifier: "Asia/Tokyo")!, year: 2024, month: 3)
    let back = try! JSONDecoder().decode(DateComponents.self, from: try! JSONEncoder().encode(c))
    r.record("equal", back == c)
    r.record("calendarIdentifierKept", back.calendar?.identifier == cal.identifier)
    r.record("calendarFirstWeekday", back.calendar?.firstWeekday)
    r.record("calendarZone", back.calendar?.timeZone.identifier)
    r.record("calendarLocaleKept", back.calendar?.locale?.identifier == cal.locale?.identifier)
    r.record("zone", back.timeZone?.identifier)
}
