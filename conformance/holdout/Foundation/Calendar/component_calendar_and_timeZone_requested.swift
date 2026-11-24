// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_calendar_and_timeZone_requested(_ r: Recorder) {
    var cal = Calendar(identifier: .buddhist)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    cal.locale = Locale(identifier: "th_TH")
    let date = Date(timeIntervalSinceReferenceDate: 771687930)  // 2025-06-15T13:45:30Z
    let dc = cal.dateComponents([.calendar, .timeZone, .year], from: date)
    r.record("calendarEqual", dc.calendar == cal)
    r.record("zone", dc.timeZone?.identifier)
    r.record("year", dc.year)
}
