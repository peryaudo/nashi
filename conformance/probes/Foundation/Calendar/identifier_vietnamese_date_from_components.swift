// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_vietnamese_date_from_components(_ r: Recorder) {
    for (k, id) in [("vietnamese", Calendar.Identifier.vietnamese), ("chinese", .chinese)] {
        var cal = Calendar(identifier: id)
        cal.timeZone = TimeZone(identifier: "UTC")!
        cal.locale = Locale(identifier: "en_US")
        let d = cal.date(from: DateComponents(era: 78, year: 42, month: 5, day: 20, hour: 12))
        r.record("\(k)_interval", d?.timeIntervalSinceReferenceDate)
        let e = cal.date(from: DateComponents(era: 78, year: 1, month: 1, day: 1, hour: 12))
        r.record("\(k)_firstInterval", e?.timeIntervalSinceReferenceDate)
    }
}
