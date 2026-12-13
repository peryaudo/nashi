// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_weekday_mismatch(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    r.record("sunday", DateComponents(calendar: cal, year: 2024, month: 3, day: 10, weekday: 1).isValidDate)
    r.record("monday", DateComponents(calendar: cal, year: 2024, month: 3, day: 10, weekday: 2).isValidDate)
}
