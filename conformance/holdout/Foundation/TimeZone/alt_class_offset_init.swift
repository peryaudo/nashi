// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_class_offset_init(_ r: Recorder) {
    for seconds in [-30, -3630, 20700, -43200] {
        let zone = NSTimeZone(forSecondsFromGMT: seconds)
        r.record("\(seconds).name", zone.name)
        r.record("\(seconds).offset", zone.secondsFromGMT)
        r.record("\(seconds).abbreviation", zone.abbreviation)
        r.record("\(seconds).daylight", zone.isDaylightSavingTime)
        r.record("\(seconds).daylightOffset", zone.daylightSavingTimeOffset)
        r.record("\(seconds).next", zone.nextDaylightSavingTimeTransition?.timeIntervalSinceReferenceDate)
    }
}
