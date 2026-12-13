// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_single_units(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.hour]
    r.record("hour", f.string(from: TimeInterval(7322)))
    f.allowedUnits = [.minute]
    r.record("minute", f.string(from: TimeInterval(7322)))
    f.allowedUnits = [.second]
    r.record("second", f.string(from: TimeInterval(7322)))
}
