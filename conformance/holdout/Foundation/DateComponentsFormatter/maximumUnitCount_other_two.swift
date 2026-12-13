// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_maximumUnitCount_other_two(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .short
    f.allowedUnits = [.day, .hour, .minute, .second]
    f.maximumUnitCount = 2
    r.record("s93599", f.string(from: TimeInterval(93599)))
    r.record("s176461", f.string(from: TimeInterval(176461)))
}
