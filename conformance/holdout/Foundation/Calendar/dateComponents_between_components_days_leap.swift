// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_components_days_leap(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = DateComponents(year: 2024, month: 1, day: 1)
    let end = DateComponents(year: 2024, month: 3, day: 1)
    let dc = cal.dateComponents([.day], from: start, to: end)
    r.record("day", dc.day)
}
