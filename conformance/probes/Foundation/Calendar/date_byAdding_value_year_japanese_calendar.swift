// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_value_year_japanese_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .japanese)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    let date = Date(timeIntervalSinceReferenceDate: 551620800)  // 2018-06-25T12:00:00Z
    let result = cal.date(byAdding: .year, value: 1, to: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
