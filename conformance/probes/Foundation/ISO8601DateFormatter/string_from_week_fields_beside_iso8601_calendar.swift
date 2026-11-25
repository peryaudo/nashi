// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_week_fields_beside_iso8601_calendar(_ r: Recorder) {
    let zone = TimeZone(identifier: "GMT")!
    let f = ISO8601DateFormatter()
    f.timeZone = zone
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    var calendar = Calendar(identifier: .iso8601)
    calendar.timeZone = zone
    let date = Date(timeIntervalSinceReferenceDate: 504964800)
    let parts = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear, .weekday], from: date)
    r.record("text", f.string(from: date))
    r.record("yearForWeekOfYear", parts.yearForWeekOfYear)
    r.record("weekOfYear", parts.weekOfYear)
    r.record("weekday", parts.weekday)
}
