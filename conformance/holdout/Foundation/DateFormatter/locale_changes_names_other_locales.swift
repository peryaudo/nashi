// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_locale_changes_names_other_locales(_ r: Recorder) {
    let locale = Locale(identifier: "it_IT")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "EEE d MMM yyyy"
    let date = Date(timeIntervalSinceReferenceDate: -31622401)  // 1999-12-31T23:59:59Z
    var strings: [String] = []
    for identifier in ["it_IT", "pt_BR", "ko_KR"] {
        f.locale = Locale(identifier: identifier)
        strings.append(f.string(from: date))
    }
    r.record("strings", strings)
}
