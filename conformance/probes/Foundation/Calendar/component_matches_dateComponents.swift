// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_matches_dateComponents(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771710400)  // 2025-06-15T20:00:00Z
    let dc = cal.dateComponents([.weekOfYear], from: date)
    r.record("same", dc.weekOfYear == cal.component(.weekOfYear, from: date))
}
