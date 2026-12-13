// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_stringFor_matches_string_from(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.day, .hour, .minute, .second]
    let components = DateComponents(day: 1, hour: 2, minute: 3)
    r.record("equal", f.string(for: components as NSDateComponents) == f.string(from: components))
    r.record("text", f.string(for: components as NSDateComponents))
}
