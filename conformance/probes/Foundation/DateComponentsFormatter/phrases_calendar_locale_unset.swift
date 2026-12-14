// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_calendar_locale_unset(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    r.record("text", f.string(from: TimeInterval(3900)))
}
