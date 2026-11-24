// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_result_formats_date(_ r: Recorder) {
    let locale = Locale(identifier: "en_GB")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = DateFormatter.dateFormat(fromTemplate: "yMMMMd", options: 0, locale: locale)
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("string", f.string(from: date))
}
