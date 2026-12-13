// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_maximumUnitCount_full_components(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.day, .hour, .minute, .second]
    f.maximumUnitCount = 2
    r.record("a", f.string(from: DateComponents(day: 1, hour: 23, minute: 59, second: 59)))
    r.record("b", f.string(from: DateComponents(hour: 1, minute: 59, second: 59)))
}
