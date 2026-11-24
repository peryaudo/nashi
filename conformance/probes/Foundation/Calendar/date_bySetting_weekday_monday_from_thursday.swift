// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_bySetting_weekday_monday_from_thursday(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771428730)  // 2025-06-12T13:45:30Z
    let result = cal.date(bySetting: .weekday, value: 2, of: date)
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
