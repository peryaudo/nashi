// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_formattingContext_approximation_text(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.minute]
    f.includesApproximationPhrase = true
    f.formattingContext = .unknown
    r.record("unknown", f.string(from: TimeInterval(300)))
    f.formattingContext = .dynamic
    r.record("dynamic", f.string(from: TimeInterval(300)))
    f.formattingContext = .standalone
    r.record("standalone", f.string(from: TimeInterval(300)))
    f.formattingContext = .listItem
    r.record("listItem", f.string(from: TimeInterval(300)))
    f.formattingContext = .beginningOfSentence
    r.record("beginningOfSentence", f.string(from: TimeInterval(300)))
    f.formattingContext = .middleOfSentence
    r.record("middleOfSentence", f.string(from: TimeInterval(300)))
}
