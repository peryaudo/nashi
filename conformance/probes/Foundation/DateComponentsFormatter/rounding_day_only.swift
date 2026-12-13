// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_rounding_day_only(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day]
    r.record("s43199", f.string(from: TimeInterval(43199)))
    r.record("s43200", f.string(from: TimeInterval(43200)))
    r.record("s86399", f.string(from: TimeInterval(86399)))
    r.record("s129600", f.string(from: TimeInterval(129600)))
}
