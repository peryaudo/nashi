// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_fractional_small_value(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour]
    f.allowsFractionalUnits = true
    r.record("flag", f.allowsFractionalUnits)
    r.record("s1", f.string(from: TimeInterval(1)))
    r.record("s36", f.string(from: TimeInterval(36)))
    r.record("s360", f.string(from: TimeInterval(360)))
}
