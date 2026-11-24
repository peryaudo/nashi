// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_timeZone_only(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/New_York")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let dc = cal.dateComponents([.timeZone], from: date)
    r.record("zone", dc.timeZone?.identifier)
    r.record("hour", dc.hour)
    r.record("year", dc.year)
}
