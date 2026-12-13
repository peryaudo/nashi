// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_fromTo_year_month_day(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .short
    f.allowedUnits = [.year, .month, .day]
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 1000000), to: Date(timeIntervalSinceReferenceDate: 100000000)))
}
