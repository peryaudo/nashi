// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_date_from_native_digits(_ r: Recorder) {
    let locale = Locale(identifier: "ar_EG")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "yyyy-MM-dd"
    r.record("date", f.date(from: "٢٠٠١-٠١-٠٢")?.timeIntervalSinceReferenceDate)
}
