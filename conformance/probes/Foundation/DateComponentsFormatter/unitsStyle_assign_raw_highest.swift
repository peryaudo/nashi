// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_unitsStyle_assign_raw_highest(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.allowedUnits = [.hour, .minute, .second]
    f.unitsStyle = DateComponentsFormatter.UnitsStyle(rawValue: 5)!
    r.record("raw", f.unitsStyle.rawValue)
    r.record("text", f.string(from: TimeInterval(3725)))
}
