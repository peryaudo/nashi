// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_components_calendar_locale_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "es_ES")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    var other = Calendar(identifier: .gregorian)
    other.locale = Locale(identifier: "fr_FR")
    other.timeZone = TimeZone(identifier: "GMT")!
    var parts = DateComponents(hour: 4, minute: 20)
    parts.calendar = other
    r.record("text", f.string(from: parts))
}
