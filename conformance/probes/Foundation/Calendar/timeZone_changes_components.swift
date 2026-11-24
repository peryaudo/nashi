// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_timeZone_changes_components(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771710400)  // 2025-06-15T20:00:00Z
    let before = cal.component(.day, from: date)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("before", before)
    r.record("after", cal.component(.day, from: date))
}
