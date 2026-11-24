// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_isDate_inSameDayAs_spring_forward_day(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let first = Date(timeIntervalSinceReferenceDate: 763191000)  // 2025-03-09T05:30:00Z
    let second = Date(timeIntervalSinceReferenceDate: 763270200)  // 2025-03-10T03:30:00Z
    r.record("same", cal.isDate(first, inSameDayAs: second))
}
