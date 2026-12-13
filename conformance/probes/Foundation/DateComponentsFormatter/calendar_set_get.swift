// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_calendar_set_get(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "fr_FR")
    calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    r.record("equal", f.calendar == calendar)
    r.record("identifier", f.calendar.map { "\($0.identifier)" })
    r.record("locale", f.calendar?.locale?.identifier)
    r.record("zone", f.calendar?.timeZone.identifier)
}
