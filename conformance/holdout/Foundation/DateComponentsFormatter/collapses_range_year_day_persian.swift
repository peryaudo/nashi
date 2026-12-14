// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_range_year_day_persian(_ r: Recorder) {
    var calendar = Calendar(identifier: .persian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .day]
    f.collapsesLargestUnit = true
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 6912000)
    r.record("texts", stride(from: 29376000, through: 67392000, by: 86400).map { f.string(from: TimeInterval($0)) })
}
