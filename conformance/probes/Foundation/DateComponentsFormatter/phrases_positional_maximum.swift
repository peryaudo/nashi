// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_positional_maximum(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.hour, .minute, .second]
    f.maximumUnitCount = 1
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    r.record("s3725", f.string(from: TimeInterval(3725)))
}
