// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_startOfDay_two_midnights(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/Havana")!
    cal.locale = Locale(identifier: "es_CU")
    let date = Date(timeIntervalSinceReferenceDate: 783795600)  // 2025-11-02T17:00:00Z
    r.record("start", cal.startOfDay(for: date).timeIntervalSinceReferenceDate)
}
