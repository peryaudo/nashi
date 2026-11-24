// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_inSameDayAs_same_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771638400)  // 2025-06-15T00:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771724799)  // 2025-06-15T23:59:59Z
    r.record("same", cal.isDate(first, inSameDayAs: second))
}
