// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_setLocalizedDateFormatFromTemplate_template_order_ignored(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.setLocalizedDateFormatFromTemplate("dMMMy")
    let first = f.dateFormat
    f.setLocalizedDateFormatFromTemplate("yMMMd")
    r.record("first", first)
    r.record("equal", first == f.dateFormat)
}
