// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_overloads_zh_Hans_CN(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "zh_Hans_CN")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .short
    f.allowedUnits = [.hour, .minute]
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    let start = Date(timeIntervalSinceReferenceDate: 0)
    r.record("interval", f.string(from: TimeInterval(3900)))
    r.record("dates", f.string(from: start, to: start.addingTimeInterval(3900)))
    r.record("components", f.string(from: DateComponents(hour: 1, minute: 5)))
}
