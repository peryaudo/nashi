// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_language_list_he_IL_short_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "he_IL")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .short
    var texts: [String?] = []
    f.allowedUnits = [.day, .hour]
    texts.append(f.string(from: DateComponents(day: 6, hour: 11)))
    f.allowedUnits = [.minute, .second]
    texts.append(f.string(from: DateComponents(minute: 2, second: 1)))
    f.allowedUnits = [.year, .month]
    texts.append(f.string(from: DateComponents(year: 1, month: 2)))
    f.allowedUnits = [.hour, .minute, .second]
    texts.append(f.string(from: DateComponents(hour: 8, minute: 12, second: 15)))
    r.record("texts", texts)
}
