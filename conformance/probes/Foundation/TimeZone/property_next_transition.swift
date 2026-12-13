// SPDX-License-Identifier: Apache-2.0
// U9: the property against the method asked at the current instant.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_property_next_transition(_ r: Recorder) {
    for identifier in ["America/New_York", "Asia/Tokyo", "GMT+0100"] {
        let zone = TimeZone(identifier: identifier)!
        let now = Date()
        let next = zone.nextDaylightSavingTimeTransition
        r.record("\(identifier).matchesMethod", next == zone.nextDaylightSavingTimeTransition(after: now))
        r.record("\(identifier).laterThanNow", next.map { $0 > now })
    }
}
