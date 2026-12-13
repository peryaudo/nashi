// SPDX-License-Identifier: Apache-2.0
// U8: a southern zone and zones without daylight saving.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_next_transition_after_january(_ r: Recorder) {
    for (identifier, seconds) in [("Australia/Sydney", 758635200), ("Asia/Tokyo", 758635200), ("Asia/Kolkata", 758635200)] {
        let zone = TimeZone(identifier: identifier)!
        let next = zone.nextDaylightSavingTimeTransition(after: Date(timeIntervalSinceReferenceDate: Double(seconds)))
        r.record("\(identifier).\(seconds)", next?.timeIntervalSinceReferenceDate)
    }
}
