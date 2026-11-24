// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_components_missing_fields_take_base_values(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = DateComponents(year: 2025, month: 1)
    let end = DateComponents(year: 2025, month: 2, day: 2, hour: 3)
    let dc = cal.dateComponents([.day, .hour], from: start, to: end)
    r.record("day", dc.day)
    r.record("hour", dc.hour)
}
