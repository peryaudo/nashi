// SPDX-License-Identifier: Apache-2.0
// U8: constant offset zones through the class.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_read_fixed_zones(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for seconds in [3600, -12600, 0] {
        let zone = NSTimeZone(forSecondsFromGMT: seconds)
        r.record("\(seconds).offset", zone.secondsFromGMT(for: j))
        r.record("\(seconds).daylight", zone.isDaylightSavingTime(for: j))
        r.record("\(seconds).daylightOffset", zone.daylightSavingTimeOffset(for: j))
        r.record("\(seconds).abbreviation", zone.abbreviation(for: j))
        r.record("\(seconds).next", zone.nextDaylightSavingTimeTransition(after: j)?.timeIntervalSinceReferenceDate)
    }
}
