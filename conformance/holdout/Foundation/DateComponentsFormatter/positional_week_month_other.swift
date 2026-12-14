// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_week_month_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.weekOfMonth, .day]
    r.record("s1000000", f.string(from: TimeInterval(1000000)))
    f.allowedUnits = [.month, .weekOfMonth, .day]
    r.record("monthDay", f.string(from: TimeInterval(8000000)))
}
