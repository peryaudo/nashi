// SPDX-License-Identifier: Apache-2.0
// U8: after 1900-01-01.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_next_transition_distant_past(_ r: Recorder) {
    for (identifier, seconds) in [("America/New_York", -3187296000), ("Europe/London", -3187296000), ("Australia/Sydney", -3187296000), ("Asia/Tokyo", -3187296000), ("Asia/Kolkata", -3187296000), ("Pacific/Chatham", -3187296000), ("America/St_Johns", -3187296000), ("Australia/Lord_Howe", -3187296000), ("Antarctica/Troll", -3187296000), ("Europe/Dublin", -3187296000), ("Africa/Casablanca", -3187296000)] {
        let zone = TimeZone(identifier: identifier)!
        let next = zone.nextDaylightSavingTimeTransition(after: Date(timeIntervalSinceReferenceDate: Double(seconds)))
        r.record("\(identifier).\(seconds)", next?.timeIntervalSinceReferenceDate)
    }
}
