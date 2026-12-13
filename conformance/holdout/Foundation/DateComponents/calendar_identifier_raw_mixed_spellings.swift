// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_calendar_identifier_raw_mixed_spellings(_ r: Recorder) {
    for raw in ["gregorian", "gregory", "Buddhist", "buddhist", "hebrew", "nope"] {
        let c = NSCalendar(identifier: NSCalendar.Identifier(rawValue: raw))
        r.record(raw, c?.calendarIdentifier.rawValue)
    }
}
