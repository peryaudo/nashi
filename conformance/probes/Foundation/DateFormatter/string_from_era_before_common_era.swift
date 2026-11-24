// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_string_from_era_before_common_era(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "G|GGGG|GGGGG|y|yyyy|u"
    var parts = DateComponents()
    parts.era = 0
    parts.year = 44
    parts.month = 6
    parts.day = 15
    parts.hour = 12
    let date = calendar.date(from: parts)
    r.record("string", date.map { f.string(from: $0) })
}
