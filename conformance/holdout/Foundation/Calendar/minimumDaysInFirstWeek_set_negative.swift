// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_minimumDaysInFirstWeek_set_negative(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.minimumDaysInFirstWeek = -1
    r.record("minimumDays", cal.minimumDaysInFirstWeek)
}
