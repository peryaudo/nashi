// SPDX-License-Identifier: Apache-2.0
// U8: after 2100-01-01.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_next_transition_far_future(_ r: Recorder) {
    for (identifier, seconds) in [("America/New_York", 3124137600), ("Europe/London", 3124137600), ("Australia/Sydney", 3124137600), ("Asia/Tokyo", 3124137600), ("Asia/Kolkata", 3124137600), ("Pacific/Chatham", 3124137600), ("America/St_Johns", 3124137600), ("Australia/Lord_Howe", 3124137600), ("Antarctica/Troll", 3124137600), ("Europe/Dublin", 3124137600), ("Africa/Casablanca", 3124137600)] {
        let zone = TimeZone(identifier: identifier)!
        let next = zone.nextDaylightSavingTimeTransition(after: Date(timeIntervalSinceReferenceDate: Double(seconds)))
        r.record("\(identifier).\(seconds)", next?.timeIntervalSinceReferenceDate)
    }
}
