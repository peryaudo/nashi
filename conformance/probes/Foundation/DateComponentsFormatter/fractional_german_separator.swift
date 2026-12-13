// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_fractional_german_separator(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "de_DE")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour]
    f.allowsFractionalUnits = true
    r.record("flag", f.allowsFractionalUnits)
    r.record("s5400", f.string(from: TimeInterval(5400)))
    r.record("s4800", f.string(from: TimeInterval(4800)))
}
