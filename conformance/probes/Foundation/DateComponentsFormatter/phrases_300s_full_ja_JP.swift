// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_300s_full_ja_JP(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "ja_JP")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.minute]
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = false
    r.record("approximation", f.string(from: TimeInterval(300)))
    f.includesApproximationPhrase = false
    f.includesTimeRemainingPhrase = true
    r.record("remaining", f.string(from: TimeInterval(300)))
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    r.record("both", f.string(from: TimeInterval(300)))
}
