// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_quarter_mismatch(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    r.record("q2Jan", DateComponents(calendar: cal, year: 2024, month: 1, day: 5, quarter: 2).isValidDate)
    r.record("q1Jan", DateComponents(calendar: cal, year: 2024, month: 1, day: 5, quarter: 1).isValidDate)
}
