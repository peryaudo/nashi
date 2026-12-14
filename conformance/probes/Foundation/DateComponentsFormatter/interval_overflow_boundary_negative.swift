// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_interval_overflow_boundary_negative(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    let values: [TimeInterval] = [-Double.greatestFiniteMagnitude / 1001, -Double.greatestFiniteMagnitude / 1000, -Double.greatestFiniteMagnitude / 999]
    r.record("texts", values.map { f.string(from: $0) })
}
