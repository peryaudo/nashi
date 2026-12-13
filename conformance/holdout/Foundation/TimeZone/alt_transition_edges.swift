// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_transition_edges(_ r: Recorder) {
    let zone = TimeZone(identifier: "Europe/Berlin")!
    for seconds in [764125199, 764125200, 782869199, 782869200] {
        let date = Date(timeIntervalSinceReferenceDate: Double(seconds))
        r.record("\(seconds).offset", zone.secondsFromGMT(for: date))
        r.record("\(seconds).daylight", zone.isDaylightSavingTime(for: date))
        r.record("\(seconds).next", zone.nextDaylightSavingTimeTransition(after: date)?.timeIntervalSinceReferenceDate)
    }
}
