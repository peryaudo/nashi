// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_islamicUmmAlQura_components_leap_day(_ r: Recorder) {
    var cal = Calendar(identifier: .islamicUmmAlQura)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: -26481600)  // 2000-02-29T12:00:00Z
    let dc = cal.dateComponents([.era, .year, .month, .day, .weekday], from: date)
    r.record("era", dc.era)
    r.record("year", dc.year)
    r.record("month", dc.month)
    r.record("day", dc.day)
    r.record("weekday", dc.weekday)
}
