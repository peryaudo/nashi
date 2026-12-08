// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_isRepeatedDay_other_icu_calendars(_ r: Recorder) {
    let ids: [(String, Calendar.Identifier)] = [
        ("hebrew", .hebrew), ("islamic", .islamic), ("islamicCivil", .islamicCivil),
        ("islamicUmmAlQura", .islamicUmmAlQura), ("dangi", .dangi), ("persian", .persian),
        ("japanese", .japanese), ("gregorian", .gregorian), ("chinese", .chinese)
    ]
    for (k, id) in ids {
        var cal = Calendar(identifier: id)
        cal.timeZone = TimeZone(identifier: "UTC")!
        cal.locale = Locale(identifier: "en_US")
        let dc = cal.dateComponents([.day, .isRepeatedDay], from: Date(timeIntervalSinceReferenceDate: 771681600))  // 2025-06-15T12:00:00Z
        r.record("\(k)_day", dc.day)
        r.record("\(k)_flag", dc.isRepeatedDay)
    }
}
