// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_year_republic_of_china(_ r: Recorder) {
    var cal = Calendar(identifier: .republicOfChina)
    cal.timeZone = TimeZone(identifier: "Asia/Taipei")!
    cal.locale = Locale(identifier: "zh_TW")
    let date = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    r.record("year", cal.component(.year, from: date))
    r.record("era", cal.component(.era, from: date))
}
