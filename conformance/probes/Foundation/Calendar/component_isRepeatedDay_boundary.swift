// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_isRepeatedDay_boundary(_ r: Recorder) {
    var cal = Calendar(identifier: .chinese)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 775742400)  // 2025-08-01T12:00:00Z
    let dc = cal.dateComponents([.month, .day, .isRepeatedDay], from: date)
    r.record("month", dc.month)
    r.record("day", dc.day)
    r.record("flag", dc.isRepeatedDay)
}
