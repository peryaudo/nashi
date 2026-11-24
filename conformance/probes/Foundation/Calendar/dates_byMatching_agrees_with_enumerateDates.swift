// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byMatching_agrees_with_enumerateDates(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    var enumerated: [Double] = []
    cal.enumerateDates(startingAfter: date, matching: DateComponents(day: 31), matchingPolicy: .nextTime) { found, _, stop in
        if let found { enumerated.append(found.timeIntervalSinceReferenceDate) }
        if enumerated.count >= 4 { stop = true }
    }
    let sequence = cal.dates(byMatching: DateComponents(day: 31), startingAt: date)
    let listed = Array(sequence.prefix(4)).map { $0.timeIntervalSinceReferenceDate }
    r.record("same", enumerated == listed)
}
