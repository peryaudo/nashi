// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_yearForWeekOfYear_add_one(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let sum = cal.date(byAdding: .yearForWeekOfYear, value: 1, to: date)
    r.record("date", sum?.timeIntervalSinceReferenceDate)
}
