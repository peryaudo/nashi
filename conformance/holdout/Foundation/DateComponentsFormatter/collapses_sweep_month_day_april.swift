// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_sweep_month_day_april(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.month, .day]
    f.collapsesLargestUnit = true
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 7776000)
    r.record("texts", (22...68).map { $0 * 86400 }.map { f.string(from: TimeInterval($0)) })
}
