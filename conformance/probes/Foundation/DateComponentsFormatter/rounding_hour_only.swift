// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_rounding_hour_only(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour]
    r.record("s1799", f.string(from: TimeInterval(1799)))
    r.record("s1800", f.string(from: TimeInterval(1800)))
    r.record("s3599", f.string(from: TimeInterval(3599)))
    r.record("s5400", f.string(from: TimeInterval(5400)))
    r.record("s7199", f.string(from: TimeInterval(7199)))
}
