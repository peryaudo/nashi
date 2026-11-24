// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Style_unlisted_value_as_dateStyle(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    let style = DateFormatter.Style(rawValue: 5)
    if let style {
        f.dateStyle = style
    }
    r.record("made", style != nil)
    r.record("stored", f.dateStyle.rawValue)
}
