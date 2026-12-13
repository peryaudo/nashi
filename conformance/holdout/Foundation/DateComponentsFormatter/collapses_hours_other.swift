// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_hours_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    f.collapsesLargestUnit = true
    r.record("flag", f.collapsesLargestUnit)
    r.record("s4500", f.string(from: TimeInterval(4500)))
    r.record("s8100", f.string(from: TimeInterval(8100)))
}
