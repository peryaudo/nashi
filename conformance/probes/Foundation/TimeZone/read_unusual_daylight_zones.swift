// SPDX-License-Identifier: Apache-2.0
// U6: two hour, negative, and suspended daylight saving.
// Abbreviations depend on the current locale; the oracle runs en_US_POSIX.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_read_unusual_daylight_zones(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let s = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    for identifier in ["Antarctica/Troll", "Europe/Dublin", "Africa/Casablanca"] {
        let zone = TimeZone(identifier: identifier)!
        for (label, date) in [("j", j), ("s", s)] {
            r.record("\(identifier).\(label).offset", zone.secondsFromGMT(for: date))
            r.record("\(identifier).\(label).daylight", zone.isDaylightSavingTime(for: date))
            r.record("\(identifier).\(label).daylightOffset", zone.daylightSavingTimeOffset(for: date))
            r.record("\(identifier).\(label).abbreviation", zone.abbreviation(for: date))
        }
    }
}
