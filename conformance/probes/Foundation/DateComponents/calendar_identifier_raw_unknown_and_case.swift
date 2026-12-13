// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_calendar_identifier_raw_unknown_and_case(_ r: Recorder) {
    for raw in ["bogus", "Gregorian", "GREGORIAN", "", "gregorian "] {
        let c = NSCalendar(identifier: NSCalendar.Identifier(rawValue: raw))
        r.record("[" + raw + "]", c?.calendarIdentifier.rawValue)
    }
}
