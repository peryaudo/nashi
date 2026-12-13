// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_fractional_day_on(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .short
    f.allowedUnits = [.day]
    f.allowsFractionalUnits = true
    r.record("flag", f.allowsFractionalUnits)
    r.record("s129600", f.string(from: TimeInterval(129600)))
    r.record("s100000", f.string(from: TimeInterval(100000)))
    r.record("s172800", f.string(from: TimeInterval(172800)))
}
