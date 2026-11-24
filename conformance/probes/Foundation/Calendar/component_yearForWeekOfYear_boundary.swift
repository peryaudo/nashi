// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_yearForWeekOfYear_boundary(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_GB")
    let date = Date(timeIntervalSinceReferenceDate: 757295999)  // 2024-12-30T23:59:59Z
    r.record("value", cal.component(.yearForWeekOfYear, from: date))
}
