// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_sweep_month_day_coptic_short_month_explicit_reference(_ r: Recorder) {
    var calendar = Calendar(identifier: .coptic)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.month, .day]

    for year in [1739, 1740] {
        let start = calendar.date(from: DateComponents(year: year, month: 12, day: 1, hour: 12))!
        let shortMonth = calendar.date(byAdding: .month, value: 1, to: start)!
        let length = calendar.range(of: .day, in: .month, for: shortMonth)!.count
        let ends = (-1...(length + 1)).map { calendar.date(byAdding: .day, value: $0, to: shortMonth)! }
        let key = String(year)
        r.record(key + "_monthLength", length)
        formatter.referenceDate = start
        for collapse in [false, true] {
            formatter.collapsesLargestUnit = collapse
            let texts = ends.map { formatter.string(from: $0.timeIntervalSince(start)) }
            r.record(key + (collapse ? "_collapsed" : "_uncollapsed"), texts)
        }
    }
}
