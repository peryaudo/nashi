// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_language_list_he_IL_abbreviated_word_forms(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "he_IL")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    var texts: [String?] = []
    f.allowedUnits = [.hour, .minute]
    texts.append(f.string(from: DateComponents(hour: 1, minute: 1)))
    f.allowedUnits = [.hour, .minute]
    texts.append(f.string(from: DateComponents(hour: 2, minute: 2)))
    f.allowedUnits = [.hour, .minute]
    texts.append(f.string(from: DateComponents(hour: 5, minute: 1)))
    f.allowedUnits = [.hour, .minute]
    texts.append(f.string(from: DateComponents(hour: 1, minute: 5)))
    f.allowedUnits = [.day, .hour]
    texts.append(f.string(from: DateComponents(day: 2, hour: 2)))
    f.allowedUnits = [.minute, .second]
    texts.append(f.string(from: DateComponents(minute: 1, second: 2)))
    f.allowedUnits = [.day, .hour, .minute]
    texts.append(f.string(from: DateComponents(day: 1, hour: 1, minute: 1)))
    r.record("texts", texts)
}
