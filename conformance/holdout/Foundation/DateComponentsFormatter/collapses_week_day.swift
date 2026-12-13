// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_week_day(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.weekOfMonth, .day]
    f.collapsesLargestUnit = true
    r.record("flag", f.collapsesLargestUnit)
    r.record("s604800", f.string(from: TimeInterval(604800)))
    r.record("s691200", f.string(from: TimeInterval(691200)))
    r.record("s1209600", f.string(from: TimeInterval(1209600)))
    r.record("s1296000", f.string(from: TimeInterval(1296000)))
}
