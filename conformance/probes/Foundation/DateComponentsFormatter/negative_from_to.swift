// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_negative_from_to(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute]
    let start = Date(timeIntervalSinceReferenceDate: 7200)
    let end = Date(timeIntervalSinceReferenceDate: 3600)
    r.record("backward", f.string(from: start, to: end))
    r.record("forward", f.string(from: end, to: start))
}
