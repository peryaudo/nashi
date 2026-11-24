// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_setLocalizedDateFormatFromTemplate_not_redone_on_locale_change(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.setLocalizedDateFormatFromTemplate("yMMMMd")
    let before = f.dateFormat
    f.locale = Locale(identifier: "en_GB")
    r.record("before", before)
    r.record("after", f.dateFormat)
}
