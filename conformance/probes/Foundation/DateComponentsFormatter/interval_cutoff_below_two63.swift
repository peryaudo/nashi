// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_interval_cutoff_below_two63(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    let values: [TimeInterval] = [1.0e18, 2.0e18, 4.0e18, 6.0e18, 8.0e18, 9.0e18, 9.2e18, 0x1p63 - 1024]
    r.record("texts", values.map { f.string(from: $0) })
}
