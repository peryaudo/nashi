// SPDX-License-Identifier: Apache-2.0
// U7 and U8 through the class.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_read_transition_edge(_ r: Recorder) {
    let zone = NSTimeZone(name: "America/New_York")!
    for seconds in [763196399, 763196400] {
        let date = Date(timeIntervalSinceReferenceDate: Double(seconds))
        r.record("\(seconds).offset", zone.secondsFromGMT(for: date))
        r.record("\(seconds).daylight", zone.isDaylightSavingTime(for: date))
        r.record("\(seconds).daylightOffset", zone.daylightSavingTimeOffset(for: date))
        r.record("\(seconds).next", zone.nextDaylightSavingTimeTransition(after: date)?.timeIntervalSinceReferenceDate)
    }
}
