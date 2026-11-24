// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_matchesComponents_nanosecond_zero_against_fraction(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930.5)  // 2025-06-15T13:45:30Z
    r.record("matches", cal.date(date, matchesComponents: DateComponents(second: 30, nanosecond: 0)))
}
