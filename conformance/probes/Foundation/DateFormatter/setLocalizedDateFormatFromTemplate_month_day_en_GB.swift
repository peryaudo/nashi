// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_setLocalizedDateFormatFromTemplate_month_day_en_GB(_ r: Recorder) {
    let locale = Locale(identifier: "en_GB")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.setLocalizedDateFormatFromTemplate("MMMMd")
    let date = Date(timeIntervalSinceReferenceDate: 410220000)  // 2013-12-31T22:20:00Z
    r.record("string", f.string(from: date))
}
