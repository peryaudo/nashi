// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_kept_after_locale_with_calendar_keyword(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US@calendar=buddhist")
    r.record("isGregorian", cal.identifier == .gregorian)
    r.record("isBuddhist", cal.identifier == .buddhist)
}
