// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_gujarati_isRepeatedDay_scan(_ r: Recorder) {
    var cal = Calendar(identifier: .gujarati)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var days: [Int] = []
    var nils = 0
    for i in 0..<62 {
        let date = Date(timeIntervalSinceReferenceDate: 769003200 + Double(i) * 86400)  // 2025-05-15T12:00:00Z + i days
        let dc = cal.dateComponents([.day, .isRepeatedDay], from: date)
        if dc.isRepeatedDay == nil { nils += 1 }
        if dc.isRepeatedDay == true, let d = dc.day { days.append(d) }
    }
    r.record("trueDays", days)
    r.record("nilCount", nils)
}
