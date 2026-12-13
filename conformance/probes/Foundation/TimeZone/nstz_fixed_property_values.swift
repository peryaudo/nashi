// SPDX-License-Identifier: Apache-2.0
// U9: properties of a zone whose values do not depend on the clock.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_fixed_property_values(_ r: Recorder) {
    let zone = NSTimeZone(forSecondsFromGMT: -16200)
    r.record("abbreviation", zone.abbreviation)
    r.record("offset", zone.secondsFromGMT)
    r.record("daylight", zone.isDaylightSavingTime)
    r.record("daylightOffset", zone.daylightSavingTimeOffset)
    r.record("next", zone.nextDaylightSavingTimeTransition?.timeIntervalSinceReferenceDate)
}
