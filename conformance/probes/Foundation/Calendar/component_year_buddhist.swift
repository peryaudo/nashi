// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_year_buddhist(_ r: Recorder) {
    var cal = Calendar(identifier: .buddhist)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "th_TH")
    let date = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    r.record("year", cal.component(.year, from: date))
}
