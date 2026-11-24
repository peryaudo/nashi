// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_locale_set_after_minimum_days(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.minimumDaysInFirstWeek = 6
    cal.locale = Locale(identifier: "en_GB")
    r.record("minimumDays", cal.minimumDaysInFirstWeek)
}
