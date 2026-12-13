// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_clock_relations(_ r: Recorder) {
    for identifier in ["Europe/Berlin", "Asia/Kathmandu"] {
        let zone = TimeZone(identifier: identifier)!
        let now = Date()
        r.record("\(identifier).offset", zone.secondsFromGMT() == zone.secondsFromGMT(for: now))
        r.record("\(identifier).abbreviation", zone.abbreviation() == zone.abbreviation(for: now))
        r.record("\(identifier).next", zone.nextDaylightSavingTimeTransition == zone.nextDaylightSavingTimeTransition(after: now))
    }
}
