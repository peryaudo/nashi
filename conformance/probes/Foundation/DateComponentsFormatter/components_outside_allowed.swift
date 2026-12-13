// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_components_outside_allowed(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.second]
    r.record("a", f.string(from: DateComponents(day: 1, second: 5)))
    r.record("b", f.string(from: DateComponents(hour: 2)))
}
