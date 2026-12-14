// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_unitsStyle_unnamed_minus_one(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.allowedUnits = [.hour, .minute, .second]
    f.unitsStyle = DateComponentsFormatter.UnitsStyle(rawValue: -1)!
    r.record("raw", f.unitsStyle.rawValue)
    r.record("text", f.string(from: TimeInterval(3725)))
}
