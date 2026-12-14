// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_range_day_second(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .second]
    f.collapsesLargestUnit = true
    r.record("texts", stride(from: 86400, through: 172800, by: 60).map { f.string(from: TimeInterval($0)) })
    r.record("opening", stride(from: 86400, through: 86520, by: 1).map { f.string(from: TimeInterval($0)) })
    r.record("closing", stride(from: 172680, through: 172800, by: 1).map { f.string(from: TimeInterval($0)) })
}
