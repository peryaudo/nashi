// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_startOfDay_matches_day_interval(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 783795600)  // 2025-11-02T17:00:00Z
    r.record("same", cal.startOfDay(for: date) == cal.dateInterval(of: .day, for: date)?.start)
}
