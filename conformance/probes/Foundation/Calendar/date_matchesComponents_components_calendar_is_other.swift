// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_matchesComponents_components_calendar_is_other(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771685200)  // 2025-06-15T13:00:00Z
    var other = Calendar(identifier: .buddhist)
    other.timeZone = TimeZone(identifier: "UTC")!
    other.locale = Locale(identifier: "en_US")
    r.record("matches", cal.date(date, matchesComponents: DateComponents(calendar: other, year: 2568)))
}
