// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_hours_threshold(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute]
    f.collapsesLargestUnit = true
    r.record("flag", f.collapsesLargestUnit)
    r.record("s3600", f.string(from: TimeInterval(3600)))
    r.record("s3660", f.string(from: TimeInterval(3660)))
    r.record("s5400", f.string(from: TimeInterval(5400)))
    r.record("s7140", f.string(from: TimeInterval(7140)))
    r.record("s7200", f.string(from: TimeInterval(7200)))
    r.record("s7260", f.string(from: TimeInterval(7260)))
    r.record("s36000", f.string(from: TimeInterval(36000)))
}
