// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_month_fallback(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.month, .weekOfMonth, .day, .hour, .minute, .second]
    r.record("s2678400", f.string(from: TimeInterval(2678400)))
    r.record("s34560000", f.string(from: TimeInterval(34560000)))
}
