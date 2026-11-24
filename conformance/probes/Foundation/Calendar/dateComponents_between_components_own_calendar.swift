// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_components_own_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var buddhist = Calendar(identifier: .buddhist)
    buddhist.timeZone = TimeZone(identifier: "UTC")!
    buddhist.locale = Locale(identifier: "en_US")
    let start = DateComponents(calendar: buddhist, year: 2568, month: 1, day: 1)
    let end = DateComponents(year: 2025, month: 1, day: 11)
    let dc = cal.dateComponents([.day], from: start, to: end)
    r.record("day", dc.day)
}
