// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_components_calendar_hebrew_month(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.day]
    f.includesTimeRemainingPhrase = true
    var other = Calendar(identifier: .hebrew)
    other.locale = Locale(identifier: "he_IL")
    other.timeZone = TimeZone(identifier: "GMT")!
    var parts = DateComponents(month: 1)
    parts.calendar = other
    r.record("text", f.string(from: parts))
}
