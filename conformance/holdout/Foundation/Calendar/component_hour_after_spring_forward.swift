// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_hour_after_spring_forward(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 763196400)  // 2025-03-09T07:00:00Z
    r.record("hour", cal.component(.hour, from: date))
    r.record("hourBefore", cal.component(.hour, from: date.addingTimeInterval(-1)))
}
