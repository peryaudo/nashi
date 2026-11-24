// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_setLocalizedDateFormatFromTemplate_hour_cycle_letter(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.setLocalizedDateFormatFromTemplate("jmm")
    let american = f.dateFormat
    f.locale = Locale(identifier: "de_DE")
    f.setLocalizedDateFormatFromTemplate("jmm")
    r.record("en_US", american)
    r.record("de_DE", f.dateFormat)
}
