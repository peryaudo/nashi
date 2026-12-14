// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_fromTo_huge_both_sides(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    let start = Date(timeIntervalSinceReferenceDate: -1.0e18)
    let end = Date(timeIntervalSinceReferenceDate: 1.0e18)
    r.record("text", f.string(from: start, to: end))
}
