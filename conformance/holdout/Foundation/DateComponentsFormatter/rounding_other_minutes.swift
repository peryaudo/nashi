// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_rounding_other_minutes(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute]
    r.record("s7170", f.string(from: TimeInterval(7170)))
    r.record("s7199_5", f.string(from: TimeInterval(7199.5)))
    r.record("s86370", f.string(from: TimeInterval(86370)))
}
