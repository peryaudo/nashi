// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_two_units_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour, .minute, .second]
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = false
    r.record("approximation", f.string(from: TimeInterval(93784)))
    f.includesApproximationPhrase = false
    f.includesTimeRemainingPhrase = true
    r.record("remaining", f.string(from: TimeInterval(93784)))
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    r.record("both", f.string(from: TimeInterval(93784)))
}
