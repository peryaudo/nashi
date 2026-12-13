// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_calendar_buddhist_years(_ r: Recorder) {
    var calendar = Calendar(identifier: .buddhist)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.year, .day]
    r.record("text", f.string(from: TimeInterval(70000000)))
}
