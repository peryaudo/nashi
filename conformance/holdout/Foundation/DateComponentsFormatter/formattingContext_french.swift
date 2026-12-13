// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_formattingContext_french(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "fr_FR")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour]
    f.includesApproximationPhrase = true
    f.formattingContext = .beginningOfSentence
    r.record("begin", f.string(from: TimeInterval(7200)))
    f.formattingContext = .middleOfSentence
    r.record("middle", f.string(from: TimeInterval(7200)))
}
