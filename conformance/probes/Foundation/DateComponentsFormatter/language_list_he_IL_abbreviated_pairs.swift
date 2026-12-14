// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_language_list_he_IL_abbreviated_pairs(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "he_IL")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    var texts: [String?] = []
    f.allowedUnits = [.day, .hour]
    texts.append(f.string(from: DateComponents(day: 3, hour: 4)))
    f.allowedUnits = [.hour, .minute]
    texts.append(f.string(from: DateComponents(hour: 2, minute: 5)))
    f.allowedUnits = [.minute, .second]
    texts.append(f.string(from: DateComponents(minute: 7, second: 9)))
    f.allowedUnits = [.year, .month]
    texts.append(f.string(from: DateComponents(year: 5, month: 6)))
    f.allowedUnits = [.month, .day]
    texts.append(f.string(from: DateComponents(month: 4, day: 3)))
    f.allowedUnits = [.weekOfMonth, .day]
    texts.append(f.string(from: DateComponents(day: 17)))
    f.allowedUnits = [.day, .hour, .minute]
    texts.append(f.string(from: DateComponents(day: 3, hour: 4, minute: 5)))
    r.record("texts", texts)
}
