// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_range_year_hour_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .hour]
    f.collapsesLargestUnit = true
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 94694400)
    r.record("texts", stride(from: 31622400, through: 63158400, by: 10800).map { f.string(from: TimeInterval($0)) })
}
