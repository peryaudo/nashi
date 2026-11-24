// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_copy_is_independent(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    var read = f.calendar
    read?.firstWeekday = 5
    r.record("formatterFirstWeekday", f.calendar?.firstWeekday)
    r.record("copyFirstWeekday", read?.firstWeekday)
}
