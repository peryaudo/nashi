// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_isRepeatedDay_chinese_without_month_day(_ r: Recorder) {
    var cal = Calendar(identifier: .chinese)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 775742400)  // 2025-08-01T12:00:00Z
    let dc = cal.dateComponents([.year, .isRepeatedDay], from: date)
    r.record("year", dc.year)
    r.record("flag", dc.isRepeatedDay)
}
