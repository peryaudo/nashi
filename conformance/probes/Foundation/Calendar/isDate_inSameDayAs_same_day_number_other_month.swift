// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_inSameDayAs_same_day_number_other_month(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 769003200)  // 2025-05-15T12:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    r.record("same", cal.isDate(first, inSameDayAs: second))
}
