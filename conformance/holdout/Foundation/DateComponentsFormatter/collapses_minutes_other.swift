// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_minutes_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .short
    f.allowedUnits = [.minute, .second]
    f.collapsesLargestUnit = true
    r.record("flag", f.collapsesLargestUnit)
    r.record("s75", f.string(from: TimeInterval(75)))
    r.record("s110", f.string(from: TimeInterval(110)))
    r.record("s130", f.string(from: TimeInterval(130)))
    r.record("s660", f.string(from: TimeInterval(660)))
}
