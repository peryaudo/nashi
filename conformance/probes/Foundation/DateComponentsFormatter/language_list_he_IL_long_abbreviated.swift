// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_language_list_he_IL_long_abbreviated(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "he_IL")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    var texts: [String?] = []
    f.allowedUnits = [.day, .hour, .minute, .second]
    texts.append(f.string(from: DateComponents(day: 1, hour: 2, minute: 3, second: 4)))
    f.allowedUnits = [.day, .hour, .minute, .second]
    texts.append(f.string(from: DateComponents(day: 3, hour: 4, minute: 5, second: 1)))
    f.allowedUnits = [.day, .hour, .minute, .second]
    texts.append(f.string(from: DateComponents(day: 4, hour: 5, minute: 6, second: 2)))
    f.allowedUnits = [.weekOfMonth, .day, .hour, .minute]
    texts.append(f.string(from: DateComponents(day: 2, hour: 3, minute: 4, weekOfMonth: 1)))
    f.allowedUnits = [.month, .weekOfMonth, .day, .hour]
    texts.append(f.string(from: DateComponents(month: 3, day: 2, hour: 5, weekOfMonth: 2)))
    f.allowedUnits = [.weekOfMonth, .day, .hour, .minute, .second]
    texts.append(f.string(from: DateComponents(day: 6, hour: 7, minute: 8, second: 9, weekOfMonth: 3)))
    f.allowedUnits = [.year, .month, .weekOfMonth, .day, .hour, .minute, .second]
    texts.append(f.string(from: DateComponents(year: 2, month: 3, day: 4, hour: 5, minute: 6, second: 7, weekOfMonth: 1)))
    r.record("texts", texts)
}
