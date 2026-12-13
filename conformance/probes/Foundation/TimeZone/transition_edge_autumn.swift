// SPDX-License-Identifier: Apache-2.0
// U7: around 2025-11-02T06:00:00Z.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_transition_edge_autumn(_ r: Recorder) {
    let zone = TimeZone(identifier: "America/New_York")!
    for seconds in [783755999, 783756000] {
        let date = Date(timeIntervalSinceReferenceDate: Double(seconds))
        r.record("\(seconds).offset", zone.secondsFromGMT(for: date))
        r.record("\(seconds).daylight", zone.isDaylightSavingTime(for: date))
        r.record("\(seconds).abbreviation", zone.abbreviation(for: date))
    }
}
