// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_three_units(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute, .second]
    f.collapsesLargestUnit = true
    r.record("flag", f.collapsesLargestUnit)
    r.record("s63", f.string(from: TimeInterval(63)))
    r.record("s3600", f.string(from: TimeInterval(3600)))
    r.record("s3663", f.string(from: TimeInterval(3663)))
    r.record("s7263", f.string(from: TimeInterval(7263)))
}
