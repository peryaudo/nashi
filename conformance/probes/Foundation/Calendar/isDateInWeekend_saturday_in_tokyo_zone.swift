// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDateInWeekend_saturday_in_tokyo_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    let date = Date(timeIntervalSinceReferenceDate: 771523200)  // 2025-06-13T16:00:00Z
    r.record("weekend", cal.isDateInWeekend(date))
}
