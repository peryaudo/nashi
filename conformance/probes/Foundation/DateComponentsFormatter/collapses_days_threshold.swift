// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_days_threshold(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    f.collapsesLargestUnit = true
    r.record("flag", f.collapsesLargestUnit)
    r.record("s86400", f.string(from: TimeInterval(86400)))
    r.record("s90000", f.string(from: TimeInterval(90000)))
    r.record("s129600", f.string(from: TimeInterval(129600)))
    r.record("s172800", f.string(from: TimeInterval(172800)))
    r.record("s176400", f.string(from: TimeInterval(176400)))
}
