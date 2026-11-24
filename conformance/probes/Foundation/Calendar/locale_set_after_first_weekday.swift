// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_locale_set_after_first_weekday(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.firstWeekday = 4
    cal.locale = Locale(identifier: "en_GB")
    r.record("firstWeekday", cal.firstWeekday)
}
