// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_gmt_static_values(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let zone = TimeZone.gmt
    r.record("identifier", zone.identifier)
    r.record("offset", zone.secondsFromGMT(for: j))
    r.record("abbreviation", zone.abbreviation(for: j))
    r.record("daylight", zone.isDaylightSavingTime(for: j))
}
