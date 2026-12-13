// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_hms_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.hour, .minute, .second]
    r.record("s45296", f.string(from: TimeInterval(45296)))
    r.record("s61", f.string(from: TimeInterval(61)))
    r.record("s9", f.string(from: TimeInterval(9)))
    r.record("s86399", f.string(from: TimeInterval(86399)))
}
