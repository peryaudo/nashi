// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_chinese_leap_month(_ r: Recorder) {
    var cal = Calendar(identifier: .chinese)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var dc = DateComponents(year: 42, month: 6, day: 1)
    dc.era = 78
    dc.isLeapMonth = true
    let result = cal.date(from: dc)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
