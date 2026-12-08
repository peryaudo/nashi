// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_date_from_no_calendar_day_past_month_end_lenient_false(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.timeZone = TimeZone(identifier: "UTC")!
    f.isLenient = false
    f.dateFormat = "yyyy-MM-dd"
    r.record("date", f.date(from: "2001-02-30")?.timeIntervalSinceReferenceDate)
}
