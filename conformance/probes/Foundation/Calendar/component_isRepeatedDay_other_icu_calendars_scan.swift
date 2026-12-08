// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_isRepeatedDay_other_icu_calendars_scan(_ r: Recorder) {
    let ids: [(String, Calendar.Identifier)] = [
        ("hebrew", .hebrew), ("islamic", .islamic), ("dangi", .dangi)
    ]
    for (k, id) in ids {
        var cal = Calendar(identifier: id)
        cal.timeZone = TimeZone(identifier: "UTC")!
        cal.locale = Locale(identifier: "en_US")
        var trues = 0
        var nils = 0
        for i in 0..<400 {
            let date = Date(timeIntervalSinceReferenceDate: 757425600 + Double(i) * 86400)  // 2025-01-01T12:00:00Z + i days
            let f = cal.dateComponents([.isRepeatedDay], from: date).isRepeatedDay
            if f == nil { nils += 1 }
            if f == true { trues += 1 }
        }
        r.record("\(k)_trues", trues)
        r.record("\(k)_nils", nils)
    }
}
