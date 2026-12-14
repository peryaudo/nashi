// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_range_year_second(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .second]
    f.collapsesLargestUnit = true
    r.record("texts", stride(from: 31536000, through: 63072000, by: 86400).map { f.string(from: TimeInterval($0)) })
    r.record("opening", stride(from: 31536000, through: 31536120, by: 1).map { f.string(from: TimeInterval($0)) })
    r.record("closing", stride(from: 63071880, through: 63072000, by: 1).map { f.string(from: TimeInterval($0)) })
}
