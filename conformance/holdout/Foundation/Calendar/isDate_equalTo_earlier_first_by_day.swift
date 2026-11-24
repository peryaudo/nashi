// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_earlier_first_by_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771638399)  // 2025-06-14T23:59:59Z
    let second = Date(timeIntervalSinceReferenceDate: 771638400)  // 2025-06-15T00:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .day))
}
