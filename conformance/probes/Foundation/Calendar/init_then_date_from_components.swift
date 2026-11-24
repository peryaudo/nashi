// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_init_then_date_from_components(_ r: Recorder) {
    var cal = Calendar(identifier: .iso8601)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = cal.date(from: DateComponents(year: 2001, month: 1, day: 1))
    r.record("date", date?.timeIntervalSinceReferenceDate)
}
