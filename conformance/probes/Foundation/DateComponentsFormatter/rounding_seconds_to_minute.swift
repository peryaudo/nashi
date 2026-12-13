// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_rounding_seconds_to_minute(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.minute, .second]
    r.record("s59_4", f.string(from: TimeInterval(59.4)))
    r.record("s59_5", f.string(from: TimeInterval(59.5)))
    r.record("s59_999", f.string(from: TimeInterval(59.999)))
}
