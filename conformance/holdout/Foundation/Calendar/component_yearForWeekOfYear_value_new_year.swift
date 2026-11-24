// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_yearForWeekOfYear_value_new_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "de_DE")
    let date = Date(timeIntervalSinceReferenceDate: 820454400)  // 2027-01-01T00:00:00Z
    r.record("value", cal.component(.yearForWeekOfYear, from: date))
}
