// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_components_overflow_kept(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute]
    r.record("a", f.string(from: DateComponents(minute: 90)))
    r.record("b", f.string(from: DateComponents(minute: 60)))
    r.record("c", f.string(from: DateComponents(hour: 30)))
}
