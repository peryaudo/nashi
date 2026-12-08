// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_date_from_no_calendar_hour_twenty_four_lenient_false(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.timeZone = TimeZone(identifier: "UTC")!
    f.isLenient = false
    f.dateFormat = "yyyy-MM-dd HH:mm"
    r.record("date", f.date(from: "2001-01-02 24:00")?.timeIntervalSinceReferenceDate)
}
