// SPDX-License-Identifier: Apache-2.0
// U8: zones of constant offset.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_next_transition_gmt_names(_ r: Recorder) {
    for (identifier, seconds) in [("GMT", 758635200), ("UTC", 758635200), ("GMT+0100", 758635200)] {
        let zone = TimeZone(identifier: identifier)!
        let next = zone.nextDaylightSavingTimeTransition(after: Date(timeIntervalSinceReferenceDate: Double(seconds)))
        r.record("\(identifier).\(seconds)", next?.timeIntervalSinceReferenceDate)
    }
}
