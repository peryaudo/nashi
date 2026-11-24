// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_startOfDay_last_instant_of_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771724799.999)  // 2025-06-15T23:59:59Z
    r.record("start", cal.startOfDay(for: date).timeIntervalSinceReferenceDate)
}
