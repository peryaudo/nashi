// SPDX-License-Identifier: Apache-2.0
// U9: the class properties against the date-taking methods.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_property_forms(_ r: Recorder) {
    for identifier in ["America/New_York", "Asia/Tokyo", "GMT+0100"] {
        let zone = NSTimeZone(name: identifier)!
        let now = Date()
        r.record("\(identifier).abbreviation", zone.abbreviation == zone.abbreviation(for: now))
        r.record("\(identifier).offset", zone.secondsFromGMT == zone.secondsFromGMT(for: now))
        r.record("\(identifier).daylight", zone.isDaylightSavingTime == zone.isDaylightSavingTime(for: now))
        r.record("\(identifier).daylightOffset", zone.daylightSavingTimeOffset == zone.daylightSavingTimeOffset(for: now))
        r.record("\(identifier).next", zone.nextDaylightSavingTimeTransition == zone.nextDaylightSavingTimeTransition(after: now))
    }
}
