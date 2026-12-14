// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_range_month_day_hebrew(_ r: Recorder) {
    var calendar = Calendar(identifier: .hebrew)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.month, .day]
    f.collapsesLargestUnit = true
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 53049600)
    r.record("texts", stride(from: 2160000, through: 8208000, by: 86400).map { f.string(from: TimeInterval($0)) })
}
