// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_components_calendar_and_time_zone_both_set(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var tokyo = Calendar(identifier: .gregorian)
    tokyo.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    tokyo.locale = Locale(identifier: "en_US")
    let start = DateComponents(calendar: tokyo, timeZone: TimeZone(identifier: "America/New_York")!, year: 2025, month: 1, day: 1)
    let end = DateComponents(year: 2025, month: 1, day: 1)
    let dc = cal.dateComponents([.hour], from: start, to: end)
    r.record("hour", dc.hour)
}
