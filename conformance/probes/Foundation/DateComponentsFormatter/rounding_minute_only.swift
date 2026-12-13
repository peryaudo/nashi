// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_rounding_minute_only(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.minute]
    r.record("s29", f.string(from: TimeInterval(29)))
    r.record("s30", f.string(from: TimeInterval(30)))
    r.record("s31", f.string(from: TimeInterval(31)))
    r.record("s89", f.string(from: TimeInterval(89)))
    r.record("s90", f.string(from: TimeInterval(90)))
    r.record("s119", f.string(from: TimeInterval(119)))
}
