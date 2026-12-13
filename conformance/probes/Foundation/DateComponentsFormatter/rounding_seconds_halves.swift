// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_rounding_seconds_halves(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.minute, .second]
    r.record("s70_4", f.string(from: TimeInterval(70.4)))
    r.record("s70_5", f.string(from: TimeInterval(70.5)))
    r.record("s70_6", f.string(from: TimeInterval(70.6)))
    r.record("s71_5", f.string(from: TimeInterval(71.5)))
}
