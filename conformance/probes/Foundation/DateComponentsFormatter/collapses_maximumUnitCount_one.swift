// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_maximumUnitCount_one(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.minute, .second]
    f.collapsesLargestUnit = true
    r.record("flag", f.collapsesLargestUnit)
    f.maximumUnitCount = 1
    r.record("s63", f.string(from: TimeInterval(63)))
    r.record("s119", f.string(from: TimeInterval(119)))
    r.record("s125", f.string(from: TimeInterval(125)))
}
