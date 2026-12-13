// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_fractional_hour_off(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour]
    f.allowsFractionalUnits = false
    r.record("flag", f.allowsFractionalUnits)
    r.record("s5400", f.string(from: TimeInterval(5400)))
    r.record("s4800", f.string(from: TimeInterval(4800)))
    r.record("s3600", f.string(from: TimeInterval(3600)))
    r.record("s3601", f.string(from: TimeInterval(3601)))
}
