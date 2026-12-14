// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_sweep_hour_second(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .second]
    f.collapsesLargestUnit = true
    r.record("aroundOne", (3500...4100).map { f.string(from: TimeInterval($0)) })
    r.record("aroundTwo", stride(from: 6600, through: 7600, by: 5).map { f.string(from: TimeInterval($0)) })
}
