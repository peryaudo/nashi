// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_minimumDaysInFirstWeek_locale_sv_SE(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "sv_SE")
    r.record("minimumDays", cal.minimumDaysInFirstWeek)
}
