// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_maximumRange_calendar_and_time_zone_units(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    r.record("calendarIsNil", cal.maximumRange(of: .calendar) == nil)
    r.record("timeZoneIsNil", cal.maximumRange(of: .timeZone) == nil)
    r.record("isLeapMonthIsNil", cal.maximumRange(of: .isLeapMonth) == nil)
}
