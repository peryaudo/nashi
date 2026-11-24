// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_setLocalizedDateFormatFromTemplate_sets_dateFormat_de_DE(_ r: Recorder) {
    let locale = Locale(identifier: "de_DE")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.setLocalizedDateFormatFromTemplate("yMMMEd")
    r.record("dateFormat", f.dateFormat)
}
