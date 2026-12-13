// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_maximumUnitCount_other_one(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    f.maximumUnitCount = 1
    r.record("s129599", f.string(from: TimeInterval(129599)))
    r.record("s129600", f.string(from: TimeInterval(129600)))
    r.record("s216000", f.string(from: TimeInterval(216000)))
}
