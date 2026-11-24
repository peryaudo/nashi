// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_equalTo_by_calendar_unit(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    let second = Date(timeIntervalSinceReferenceDate: 803217600)  // 2026-06-15T12:00:00Z
    r.record("equal", cal.isDate(first, equalTo: second, toGranularity: .calendar))
}
