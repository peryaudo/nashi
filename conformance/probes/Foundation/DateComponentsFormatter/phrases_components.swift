// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_components(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    r.record("a", f.string(from: DateComponents(hour: 1, minute: 1)))
}
