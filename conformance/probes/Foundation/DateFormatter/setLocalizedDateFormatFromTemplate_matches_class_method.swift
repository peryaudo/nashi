// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_setLocalizedDateFormatFromTemplate_matches_class_method(_ r: Recorder) {
    let locale = Locale(identifier: "fr_FR")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.setLocalizedDateFormatFromTemplate("yMMMdHm")
    let viaClass = DateFormatter.dateFormat(fromTemplate: "yMMMdHm", options: 0, locale: locale)
    r.record("viaInstance", f.dateFormat)
    r.record("equal", f.dateFormat == viaClass)
}
