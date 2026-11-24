// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_same_week_by_weekOfYear_saturday_first(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.firstWeekday = 7
    let first = Date(timeIntervalSinceReferenceDate: 771508800)  // 2025-06-13T12:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 771595200)  // 2025-06-14T12:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .weekOfYear))
}
