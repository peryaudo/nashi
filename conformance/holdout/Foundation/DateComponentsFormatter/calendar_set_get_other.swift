// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_calendar_set_get_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "de_DE")
    calendar.timeZone = TimeZone(identifier: "America/Denver")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    r.record("equal", f.calendar == calendar)
    r.record("locale", f.calendar?.locale?.identifier)
}
