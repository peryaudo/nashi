// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_gujarati_days_of_june_2025(_ r: Recorder) {
    var cal = Calendar(identifier: .gujarati)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var seq: [Int] = []
    for i in 0..<30 {
        let date = Date(timeIntervalSinceReferenceDate: 770472000 + Double(i) * 86400)  // 2025-06-01T12:00:00Z + i days
        seq.append(cal.component(.day, from: date))
    }
    r.record("days", seq)
    r.record("contains1", seq.contains(1))
}
