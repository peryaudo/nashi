// SPDX-License-Identifier: Apache-2.0
// U7: around 2025-03-09T07:00:00Z.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_transition_edge_spring(_ r: Recorder) {
    let zone = TimeZone(identifier: "America/New_York")!
    for seconds in [763196399, 763196400] {
        let date = Date(timeIntervalSinceReferenceDate: Double(seconds))
        r.record("\(seconds).offset", zone.secondsFromGMT(for: date))
        r.record("\(seconds).daylight", zone.isDaylightSavingTime(for: date))
        r.record("\(seconds).abbreviation", zone.abbreviation(for: date))
    }
}
