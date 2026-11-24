// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_in_fraction_of_second(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771681600.125)  // 2025-06-15T12:00:00Z
    let dc = cal.dateComponents(in: TimeZone(identifier: "UTC")!, from: date)
    r.record("second", dc.second)
    r.record("nanosecond", dc.nanosecond)
}
