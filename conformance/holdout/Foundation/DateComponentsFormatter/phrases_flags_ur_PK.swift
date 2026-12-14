// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_flags_ur_PK(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "ur_PK")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    func element() -> [String?] {
        [f.string(from: TimeInterval(13200)), f.string(from: DateComponents(hour: 3, minute: 40))]
    }
    r.record("none", element())
    f.includesApproximationPhrase = true
    r.record("approximation", element())
    f.includesTimeRemainingPhrase = true
    r.record("both", element())
    f.includesApproximationPhrase = false
    r.record("remaining", element())
}
