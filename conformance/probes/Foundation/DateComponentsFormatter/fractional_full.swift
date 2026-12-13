// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_fractional_full(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.minute]
    f.allowsFractionalUnits = true
    r.record("flag", f.allowsFractionalUnits)
    r.record("s90", f.string(from: TimeInterval(90)))
    r.record("s100", f.string(from: TimeInterval(100)))
    r.record("s60", f.string(from: TimeInterval(60)))
}
