// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_inSameDayAs_fall_back_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 783750600)  // 2025-11-02T04:30:00Z
    let second = Date(timeIntervalSinceReferenceDate: 783837000)  // 2025-11-03T04:30:00Z
    r.record("same", cal.isDate(first, inSameDayAs: second))
}
