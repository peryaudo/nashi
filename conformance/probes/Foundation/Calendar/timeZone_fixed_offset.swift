// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_timeZone_fixed_offset(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    cal.timeZone = TimeZone(secondsFromGMT: 19800)!
    r.record("offset", cal.timeZone.secondsFromGMT(for: date))
    r.record("hour", cal.component(.hour, from: date))
    r.record("minute", cal.component(.minute, from: date))
}
