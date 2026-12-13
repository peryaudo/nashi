// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_other_dates(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    r.record("dec31", DateComponents(calendar: cal, year: 2025, month: 12, day: 31).isValidDate)
    r.record("month13", DateComponents(calendar: cal, year: 2025, month: 13, day: 1).isValidDate)
    r.record("day0", DateComponents(calendar: cal, year: 2025, month: 1, day: 0).isValidDate)
}
