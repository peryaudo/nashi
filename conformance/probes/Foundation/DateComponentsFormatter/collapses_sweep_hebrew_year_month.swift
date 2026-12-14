// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_sweep_hebrew_year_month(_ r: Recorder) {
    var calendar = Calendar(identifier: .hebrew)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .month]
    f.collapsesLargestUnit = true
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 53049600)
    r.record("texts", (340...450).map { $0 * 86400 }.map { f.string(from: TimeInterval($0)) })
}
