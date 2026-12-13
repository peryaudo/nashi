// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_dhms_one_day(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.day, .hour, .minute, .second]
    r.record("s90061", f.string(from: TimeInterval(90061)))
    r.record("s86400", f.string(from: TimeInterval(86400)))
    r.record("s172800", f.string(from: TimeInterval(172800)))
}
