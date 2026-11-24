// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySetting_result_matches_components(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let result = cal.date(bySetting: .weekday, value: 6, of: date)
    var matches: Bool? = nil
    if let result {
        matches = cal.date(result, matchesComponents: DateComponents(weekday: 6))
    }
    r.record("matches", matches)
}
