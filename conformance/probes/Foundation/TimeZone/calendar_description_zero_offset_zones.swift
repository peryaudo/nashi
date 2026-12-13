// SPDX-License-Identifier: Apache-2.0
// U42: the zone text of a Calendar description, by how the zero-offset zone was made.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_calendar_description_zero_offset_zones(_ r: Recorder) {
    let zones: [(String, TimeZone)] = [
        ("seconds0", TimeZone(secondsFromGMT: 0)!),
        ("static", .gmt),
        ("gmt", TimeZone(identifier: "GMT")!),
        ("utc", TimeZone(identifier: "UTC")!),
        ("gmtPlus0", TimeZone(identifier: "GMT+0")!),
        ("abbreviation", TimeZone(abbreviation: "GMT")!),
    ]
    for (label, zone) in zones {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        calendar.timeZone = zone
        let text = calendar.description
        guard let start = text.range(of: "time zone: "),
              let end = text.range(of: " firstWeekday:", range: start.upperBound..<text.endIndex)
        else {
            r.record("\(label).calendarZoneText", text)
            continue
        }
        r.record("\(label).calendarZoneText", String(text[start.upperBound..<end.lowerBound]))
        r.record("\(label).identifier", calendar.timeZone.identifier)
        r.record("\(label).zoneDescription", calendar.timeZone.description)
    }
}
