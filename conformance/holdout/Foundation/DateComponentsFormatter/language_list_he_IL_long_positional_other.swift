// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_language_list_he_IL_long_positional_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "he_IL")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    var texts: [String?] = []
    f.allowedUnits = [.day, .hour, .minute, .second]
    texts.append(f.string(from: DateComponents(day: 6, hour: 11, minute: 12, second: 15)))
    f.allowedUnits = [.day, .hour, .minute, .second]
    texts.append(f.string(from: DateComponents(day: 2, hour: 1, minute: 2, second: 1)))
    f.allowedUnits = [.weekOfMonth, .day, .hour, .minute]
    texts.append(f.string(from: DateComponents(day: 5, hour: 9, minute: 1, weekOfMonth: 2)))
    f.allowedUnits = [.year, .month, .weekOfMonth, .day, .hour, .minute, .second]
    texts.append(f.string(from: DateComponents(year: 4, month: 5, day: 3, hour: 2, minute: 1, second: 2, weekOfMonth: 2)))
    r.record("texts", texts)
}
