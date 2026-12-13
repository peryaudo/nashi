// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_calendar_identifier_raw_legacy_spellings(_ r: Recorder) {
    for raw in ["gregorian", "iso8601", "buddhist", "japanese", "chinese", "republicofchina"] {
        let c = NSCalendar(identifier: NSCalendar.Identifier(rawValue: raw))
        r.record(raw, c?.calendarIdentifier.rawValue)
    }
}
