// SPDX-License-Identifier: Apache-2.0
// U8: the offset change of 2014 in a zone without daylight saving, after 2011-01-01.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_next_transition_offset_change(_ r: Recorder) {
    for (identifier, seconds) in [("Europe/Moscow", 315532800)] {
        let zone = TimeZone(identifier: identifier)!
        let next = zone.nextDaylightSavingTimeTransition(after: Date(timeIntervalSinceReferenceDate: Double(seconds)))
        r.record("\(identifier).\(seconds)", next?.timeIntervalSinceReferenceDate)
    }
}
