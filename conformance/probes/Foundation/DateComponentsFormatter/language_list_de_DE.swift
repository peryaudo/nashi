// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_language_list_de_DE(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "de_DE")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.allowedUnits = [.day, .hour, .minute, .second]
    f.unitsStyle = .positional
    r.record("positional", f.string(from: DateComponents(day: 2, hour: 3, minute: 4, second: 5)))
    f.unitsStyle = .abbreviated
    r.record("abbreviated", f.string(from: DateComponents(day: 2, hour: 3, minute: 4, second: 5)))
    f.unitsStyle = .short
    r.record("short", f.string(from: DateComponents(day: 2, hour: 3, minute: 4, second: 5)))
    f.unitsStyle = .full
    r.record("full", f.string(from: DateComponents(day: 2, hour: 3, minute: 4, second: 5)))
    f.unitsStyle = .spellOut
    r.record("spellOut", f.string(from: DateComponents(day: 2, hour: 3, minute: 4, second: 5)))
    f.unitsStyle = .brief
    r.record("brief", f.string(from: DateComponents(day: 2, hour: 3, minute: 4, second: 5)))
}
