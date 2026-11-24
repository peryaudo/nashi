// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_era_japanese(_ r: Recorder) {
    var cal = Calendar(identifier: .japanese)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    let result = cal.date(from: DateComponents(era: 236, year: 1, month: 5, day: 1))
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
