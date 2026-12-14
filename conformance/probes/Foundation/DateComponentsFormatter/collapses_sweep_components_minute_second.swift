// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_sweep_components_minute_second(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.minute, .second]
    f.collapsesLargestUnit = true
    r.record("one", (0...59).map { f.string(from: DateComponents(minute: 1, second: $0)) })
    r.record("two", (0...59).map { f.string(from: DateComponents(minute: 2, second: $0)) })
}
