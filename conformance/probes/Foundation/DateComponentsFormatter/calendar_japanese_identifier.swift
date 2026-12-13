// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_calendar_japanese_identifier(_ r: Recorder) {
    var calendar = Calendar(identifier: .japanese)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .month, .day]
    r.record("text", f.string(from: TimeInterval(40000000)))
}
