// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_components_calendar_is_other(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var other = Calendar(identifier: .buddhist)
    other.timeZone = TimeZone(identifier: "UTC")!
    other.locale = Locale(identifier: "en_US")
    let dc = DateComponents(calendar: other, year: 2568, month: 6, day: 15)
    let result = cal.date(from: dc)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
