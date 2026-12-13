// SPDX-License-Identifier: Apache-2.0
// U44 with other inputs: the calendar's zone text in a DateComponents description.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_components_zone_text(_ r: Recorder) {
    let zones: [(String, TimeZone)] = [
        ("abbreviationUTC", TimeZone(abbreviation: "UTC")!),
        ("gmtMinus0", TimeZone(identifier: "GMT-0")!),
        ("secondsNegativeZero", TimeZone(secondsFromGMT: -0)!),
        ("foundationStatic", NSTimeZone(forSecondsFromGMT: 0) as TimeZone),
    ]
    for (label, zone) in zones {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_GB")
        calendar.timeZone = TimeZone(identifier: "Europe/Paris")!
        calendar.timeZone = zone

        var components = DateComponents(calendar: calendar, month: 3, day: 9)
        r.record("\(label).withoutTimeZone", components.description)

        components.timeZone = TimeZone(identifier: "Asia/Kolkata")!
        r.record("\(label).withTimeZone", components.description)
    }
}
