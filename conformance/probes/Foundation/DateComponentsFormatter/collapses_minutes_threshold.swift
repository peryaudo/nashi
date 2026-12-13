// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_minutes_threshold(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.minute, .second]
    f.collapsesLargestUnit = true
    r.record("flag", f.collapsesLargestUnit)
    r.record("s60", f.string(from: TimeInterval(60)))
    r.record("s61", f.string(from: TimeInterval(61)))
    r.record("s63", f.string(from: TimeInterval(63)))
    r.record("s90", f.string(from: TimeInterval(90)))
    r.record("s99", f.string(from: TimeInterval(99)))
    r.record("s100", f.string(from: TimeInterval(100)))
    r.record("s119", f.string(from: TimeInterval(119)))
    r.record("s120", f.string(from: TimeInterval(120)))
    r.record("s121", f.string(from: TimeInterval(121)))
    r.record("s125", f.string(from: TimeInterval(125)))
    r.record("s180", f.string(from: TimeInterval(180)))
    r.record("s3600", f.string(from: TimeInterval(3600)))
}
