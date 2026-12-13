// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_calendar_value_copy(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour]
    calendar.locale = Locale(identifier: "de_DE")
    r.record("text", f.string(from: TimeInterval(3600)))
    r.record("locale", f.calendar?.locale?.identifier)
}
