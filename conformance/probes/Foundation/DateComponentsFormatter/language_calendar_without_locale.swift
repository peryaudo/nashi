// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_language_calendar_without_locale(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    let text = f.string(from: TimeInterval(3725))
    calendar.locale = Locale.current
    f.calendar = calendar
    r.record("matchesCurrentLocale", text == f.string(from: TimeInterval(3725)))
    calendar.locale = Locale(identifier: "en_US")
    f.calendar = calendar
    r.record("matchesEnglishUS", text == f.string(from: TimeInterval(3725)))
}
