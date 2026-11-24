// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_nextDate_chinese_leap_month(_ r: Recorder) {
    var cal = Calendar(identifier: .chinese)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 757382400)  // 2025-01-01T00:00:00Z
    var dc = DateComponents(month: 6, day: 1)
    dc.isLeapMonth = true
    let result = cal.nextDate(after: date, matching: dc, matchingPolicy: .nextTime)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
