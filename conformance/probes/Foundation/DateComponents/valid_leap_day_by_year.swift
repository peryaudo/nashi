// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_leap_day_by_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    r.record("y2023", DateComponents(calendar: cal, year: 2023, month: 2, day: 29).isValidDate)
    r.record("y2024", DateComponents(calendar: cal, year: 2024, month: 2, day: 29).isValidDate)
    r.record("apr31", DateComponents(calendar: cal, year: 2024, month: 4, day: 31).isValidDate)
}
