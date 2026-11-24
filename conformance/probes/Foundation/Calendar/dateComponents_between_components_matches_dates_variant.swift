// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_components_matches_dates_variant(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = DateComponents(year: 2023, month: 11, day: 30)
    let end = DateComponents(year: 2025, month: 6, day: 15)
    let dc = cal.dateComponents([.year, .month, .day], from: start, to: end)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
}
