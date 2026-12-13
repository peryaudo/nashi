// SPDX-License-Identifier: Apache-2.0
// U8: before, on, and after a transition.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_next_transition_new_york(_ r: Recorder) {
    for (identifier, seconds) in [("America/New_York", 758635200), ("America/New_York", 763196399), ("America/New_York", 763196400), ("America/New_York", 783756000)] {
        let zone = TimeZone(identifier: identifier)!
        let next = zone.nextDaylightSavingTimeTransition(after: Date(timeIntervalSinceReferenceDate: Double(seconds)))
        r.record("\(identifier).\(seconds)", next?.timeIntervalSinceReferenceDate)
    }
}
