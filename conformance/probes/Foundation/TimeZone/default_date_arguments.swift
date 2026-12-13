// SPDX-License-Identifier: Apache-2.0
// U9: the default date argument against a date read just before.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_default_date_arguments(_ r: Recorder) {
    for identifier in ["America/New_York", "Asia/Tokyo", "GMT+0100"] {
        let zone = TimeZone(identifier: identifier)!
        let now = Date()
        r.record("\(identifier).offset", zone.secondsFromGMT() == zone.secondsFromGMT(for: now))
        r.record("\(identifier).daylight", zone.isDaylightSavingTime() == zone.isDaylightSavingTime(for: now))
        r.record("\(identifier).daylightOffset", zone.daylightSavingTimeOffset() == zone.daylightSavingTimeOffset(for: now))
        r.record("\(identifier).abbreviation", zone.abbreviation() == zone.abbreviation(for: now))
    }
}
