// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_flags_fa_IR(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "fa_IR")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    func element() -> [String?] {
        [f.string(from: TimeInterval(7500)), f.string(from: DateComponents(hour: 2, minute: 5))]
    }
    r.record("none", element())
    f.includesApproximationPhrase = true
    r.record("approximation", element())
    f.includesTimeRemainingPhrase = true
    r.record("both", element())
    f.includesApproximationPhrase = false
    r.record("remaining", element())
}
