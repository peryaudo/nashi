// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_malayalam_year_2025_repeated_days(_ r: Recorder) {
    var cal = Calendar(identifier: .malayalam)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var trueIndexes: [Int] = []
    var nils = 0
    for i in 0..<365 {
        let date = Date(timeIntervalSinceReferenceDate: 757425600 + Double(i) * 86400)  // 2025-01-01T12:00:00Z + i days
        let dc = cal.dateComponents([.isRepeatedDay], from: date)
        if dc.isRepeatedDay == nil { nils += 1 }
        if dc.isRepeatedDay == true { trueIndexes.append(i) }
    }
    r.record("trueIndexes", trueIndexes)
    r.record("nilCount", nils)
}
