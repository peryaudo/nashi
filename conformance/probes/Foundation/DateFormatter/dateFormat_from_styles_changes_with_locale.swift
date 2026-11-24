// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormat_from_styles_changes_with_locale(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .medium
    let american = f.dateFormat
    f.locale = Locale(identifier: "ja_JP")
    r.record("en_US", american)
    r.record("ja_JP", f.dateFormat)
}
