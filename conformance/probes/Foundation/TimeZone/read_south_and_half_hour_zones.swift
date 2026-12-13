// SPDX-License-Identifier: Apache-2.0
// U6: southern and part-hour zones.
// Abbreviations depend on the current locale; the oracle runs en_US_POSIX.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_read_south_and_half_hour_zones(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let s = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    for identifier in ["Australia/Sydney", "Pacific/Chatham", "America/St_Johns", "Australia/Lord_Howe"] {
        let zone = TimeZone(identifier: identifier)!
        for (label, date) in [("j", j), ("s", s)] {
            r.record("\(identifier).\(label).offset", zone.secondsFromGMT(for: date))
            r.record("\(identifier).\(label).daylight", zone.isDaylightSavingTime(for: date))
            r.record("\(identifier).\(label).daylightOffset", zone.daylightSavingTimeOffset(for: date))
            r.record("\(identifier).\(label).abbreviation", zone.abbreviation(for: date))
        }
    }
}
