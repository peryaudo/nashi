// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_century_leap_years(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    r.record("y1900", DateComponents(calendar: cal, year: 1900, month: 2, day: 29).isValidDate)
    r.record("y2000", DateComponents(calendar: cal, year: 2000, month: 2, day: 29).isValidDate)
}
