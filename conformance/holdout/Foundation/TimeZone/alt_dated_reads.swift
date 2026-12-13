// SPDX-License-Identifier: Apache-2.0
// The oracle runs en_US_POSIX; abbreviations depend on it.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_dated_reads(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 748000000)
    let b = Date(timeIntervalSinceReferenceDate: 810000000)
    for identifier in ["America/Chicago", "Europe/Berlin", "Pacific/Auckland", "Asia/Kathmandu"] {
        let zone = TimeZone(identifier: identifier)!
        let object = NSTimeZone(name: identifier)!
        for (label, date) in [("a", a), ("b", b)] {
            r.record("\(identifier).\(label).offset", zone.secondsFromGMT(for: date))
            r.record("\(identifier).\(label).daylight", zone.isDaylightSavingTime(for: date))
            r.record("\(identifier).\(label).daylightOffset", zone.daylightSavingTimeOffset(for: date))
            r.record("\(identifier).\(label).abbreviation", zone.abbreviation(for: date))
            r.record("\(identifier).\(label).classOffset", object.secondsFromGMT(for: date))
            r.record("\(identifier).\(label).classAbbreviation", object.abbreviation(for: date))
            r.record("\(identifier).\(label).classDaylight", object.isDaylightSavingTime(for: date))
            r.record("\(identifier).\(label).classDaylightOffset", object.daylightSavingTimeOffset(for: date))
        }
    }
}
