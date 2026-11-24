// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_startOfDay_spring_forward_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763228800)  // 2025-03-09T16:00:00Z
    r.record("start", cal.startOfDay(for: date).timeIntervalSinceReferenceDate)
}
