// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_startOfDay_hebrew_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .hebrew)
    cal.timeZone = TimeZone(identifier: "Asia/Jerusalem")!
    cal.locale = Locale(identifier: "he_IL")
    let date = Date(timeIntervalSinceReferenceDate: 771710400)  // 2025-06-15T20:00:00Z
    r.record("start", cal.startOfDay(for: date).timeIntervalSinceReferenceDate)
}
