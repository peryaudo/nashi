// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_range_hour_second_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .second]
    f.collapsesLargestUnit = true
    r.record("texts", stride(from: 10800, through: 14400, by: 1).map { f.string(from: TimeInterval($0)) })
}
