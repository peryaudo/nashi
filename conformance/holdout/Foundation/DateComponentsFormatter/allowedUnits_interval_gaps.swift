// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_allowedUnits_interval_gaps(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .short
    f.allowedUnits = [.day, .minute]
    r.record("s93784", f.string(from: TimeInterval(93784)))
    f.allowedUnits = [.year, .hour]
    r.record("yearHour", f.string(from: TimeInterval(40000000)))
}
