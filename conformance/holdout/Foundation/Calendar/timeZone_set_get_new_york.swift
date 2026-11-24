// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_timeZone_set_get_new_york(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 758602800)  // 2025-01-15T03:00:00Z
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    r.record("identifier", cal.timeZone.identifier)
    r.record("day", cal.component(.day, from: date))
    r.record("hour", cal.component(.hour, from: date))
}
