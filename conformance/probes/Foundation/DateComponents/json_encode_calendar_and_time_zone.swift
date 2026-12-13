// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct CalPayload: Decodable {
    var current: Int?
    var firstWeekday: Int
    var identifier: String
    var timeZone: [String: String]
}

private struct CompsPayload: Decodable {
    var calendar: CalPayload
    var timeZone: [String: String]
    var year: Int
}

func probe_Foundation_DateComponents_json_encode_calendar_and_time_zone(_ r: Recorder) {
    var cal = Calendar.current
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.firstWeekday = 3
    let c = DateComponents(calendar: cal, timeZone: TimeZone(identifier: "Asia/Tokyo")!, year: 2024)
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    let nested = try! enc.encode(c)
    let standalone = try! enc.encode(cal)
    let n = try! JSONDecoder().decode(CompsPayload.self, from: nested)
    r.record("year", n.year)
    r.record("zone", n.timeZone["identifier"])
    r.record("calendarZone", n.calendar.timeZone["identifier"])
    r.record("calendarFirstWeekday", n.calendar.firstWeekday)
    r.record("calendarIdentifierMatchesCurrent", n.calendar.identifier == "\(Calendar.current.identifier)")
    let s = try! JSONDecoder().decode(CalPayload.self, from: standalone)
    r.record("nestedMarkerEqualsStandalone", n.calendar.current == s.current)
    r.record("nestedCalendarEqualsStandaloneText",
             String(data: nested, encoding: .utf8)!.contains(String(data: standalone, encoding: .utf8)!))
}
