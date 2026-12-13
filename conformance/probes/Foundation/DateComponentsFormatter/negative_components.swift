// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_negative_components(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute]
    r.record("minute", f.string(from: DateComponents(minute: -5)))
    r.record("mixed", f.string(from: DateComponents(hour: 1, minute: -30)))
    r.record("both", f.string(from: DateComponents(hour: -1, minute: -30)))
}
