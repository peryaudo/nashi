// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateInterval_era_japanese(_ r: Recorder) {
    var cal = Calendar(identifier: .japanese)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    let date = Date(timeIntervalSinceReferenceDate: 768657600)  // 2025-05-11T12:00:00Z
    let interval = cal.dateInterval(of: .era, for: date)
    r.record("start", interval?.start.timeIntervalSinceReferenceDate)
    r.record("duration", interval?.duration)
}
