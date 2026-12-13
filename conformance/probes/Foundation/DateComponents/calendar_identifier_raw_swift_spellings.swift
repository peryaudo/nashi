// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_calendar_identifier_raw_swift_spellings(_ r: Recorder) {
    for raw in ["gregory", "iso8601", "roc", "islamic-civil", "ethiopic-amete-alem", "coptic"] {
        let c = NSCalendar(identifier: NSCalendar.Identifier(rawValue: raw))
        r.record(raw, c?.calendarIdentifier.rawValue)
    }
}
