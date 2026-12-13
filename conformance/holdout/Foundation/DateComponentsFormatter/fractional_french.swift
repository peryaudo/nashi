// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_fractional_french(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "fr_FR")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.minute]
    f.allowsFractionalUnits = true
    r.record("flag", f.allowsFractionalUnits)
    r.record("s90", f.string(from: TimeInterval(90)))
    r.record("s130", f.string(from: TimeInterval(130)))
}
