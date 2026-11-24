// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_isLeapMonth_value(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let dc = cal.dateComponents([.isLeapMonth], from: date)
    r.record("value", dc.value(for: .isLeapMonth))
    r.record("flag", dc.isLeapMonth)
}
