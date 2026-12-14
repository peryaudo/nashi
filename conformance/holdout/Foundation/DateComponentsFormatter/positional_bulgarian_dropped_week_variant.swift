// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_bulgarian_dropped_week_variant(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "bg_BG")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.referenceDate = Date(timeIntervalSinceReferenceDate: 0)
    formatter.unitsStyle = .positional
    formatter.allowedUnits = [.month, .weekOfMonth, .day, .hour, .minute]
    formatter.zeroFormattingBehavior = [.dropMiddle, .dropTrailing]

    r.record("withClock", formatter.string(from: DateComponents(
        month: 2, day: 4, hour: 5, minute: 6, weekOfMonth: 0)))
    r.record("calendarOnly", formatter.string(from: DateComponents(
        month: 2, day: 4, hour: 0, minute: 0, weekOfMonth: 0)))
}
