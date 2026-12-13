// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_transition_search(_ r: Recorder) {
    for (identifier, seconds) in [("America/Sao_Paulo", 758635200), ("Asia/Kathmandu", 0), ("Pacific/Apia", 315532800), ("Pacific/Auckland", 3600000000), ("Europe/Paris", -3500000000)] {
        let date = Date(timeIntervalSinceReferenceDate: Double(seconds))
        r.record(identifier, TimeZone(identifier: identifier)!.nextDaylightSavingTimeTransition(after: date)?.timeIntervalSinceReferenceDate)
        r.record("class.\(identifier)", NSTimeZone(name: identifier)!.nextDaylightSavingTimeTransition(after: date)?.timeIntervalSinceReferenceDate)
    }
}
