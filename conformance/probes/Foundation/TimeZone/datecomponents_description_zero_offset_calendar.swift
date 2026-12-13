// SPDX-License-Identifier: Apache-2.0
// U44: the zone text of the calendar in a DateComponents description, by how the zero-offset
// zone was made, without and with that zone as the components' own.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_datecomponents_description_zero_offset_calendar(_ r: Recorder) {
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

        var components = DateComponents()
        components.calendar = calendar
        components.year = 2024
        r.record("\(label).withoutTimeZone", components.description)

        components.timeZone = zone
        r.record("\(label).withTimeZone", components.description)
    }
}
