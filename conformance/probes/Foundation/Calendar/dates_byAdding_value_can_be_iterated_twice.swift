// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dates_byAdding_value_can_be_iterated_twice(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771685200)  // 2025-06-15T13:00:00Z
    let sequence = cal.dates(byAdding: .day, value: 1, startingAt: date)
    let first = Array(sequence.prefix(2)).map { $0.timeIntervalSinceReferenceDate }
    let second = Array(sequence.prefix(2)).map { $0.timeIntervalSinceReferenceDate }
    r.record("same", first == second)
    r.record("count", first.count)
}
