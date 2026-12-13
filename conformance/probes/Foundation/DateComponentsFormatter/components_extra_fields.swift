// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_components_extra_fields(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.minute, .second]
    var c = DateComponents(minute: 1, second: 2, nanosecond: 900_000_000)
    r.record("nanosecond", f.string(from: c))
    c = DateComponents(era: 1, minute: 3, weekday: 4)
    r.record("eraWeekday", f.string(from: c))
    c = DateComponents(minute: 4)
    c.calendar = Calendar(identifier: .gregorian)
    r.record("calendarSet", f.string(from: c))
}
