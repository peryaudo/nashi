// SPDX-License-Identifier: Apache-2.0
// U6 through the class. The oracle runs en_US_POSIX.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_read_dated_zones(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let s = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    for name in ["America/New_York", "Australia/Sydney", "Europe/Dublin"] {
        let zone = NSTimeZone(name: name)!
        for (label, date) in [("j", j), ("s", s)] {
            r.record("\(name).\(label).offset", zone.secondsFromGMT(for: date))
            r.record("\(name).\(label).daylight", zone.isDaylightSavingTime(for: date))
            r.record("\(name).\(label).daylightOffset", zone.daylightSavingTimeOffset(for: date))
            r.record("\(name).\(label).abbreviation", zone.abbreviation(for: date))
        }
    }
}
