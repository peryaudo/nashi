// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_non_adjacent_units(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.hour, .second]
    f.unitsStyle = .abbreviated
    r.record("units", f.allowedUnits.rawValue)
    r.record("s3725", f.string(from: TimeInterval(3725)))
    f.allowedUnits = [.day, .minute]
    r.record("dayMinute", f.string(from: TimeInterval(90061)))
}
