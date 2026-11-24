// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_copy_keeps_all_settings(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    cal.firstWeekday = 3
    cal.minimumDaysInFirstWeek = 5
    let copy = cal
    r.record("zone", copy.timeZone.identifier)
    r.record("locale", copy.locale?.identifier)
    r.record("firstWeekday", copy.firstWeekday)
    r.record("minimumDays", copy.minimumDaysInFirstWeek)
}
