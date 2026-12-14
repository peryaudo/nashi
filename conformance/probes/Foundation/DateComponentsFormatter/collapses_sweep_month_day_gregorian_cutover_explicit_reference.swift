// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_sweep_month_day_gregorian_cutover_explicit_reference(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let start = calendar.date(from: DateComponents(year: 1582, month: 9, day: 1, hour: 12))!
    let october = calendar.date(byAdding: .month, value: 1, to: start)!
    let november = calendar.date(byAdding: .month, value: 1, to: october)!
    let elapsedDays = calendar.dateComponents([.day], from: october, to: november).day!
    let ends = (0...elapsedDays).map { calendar.date(byAdding: .day, value: $0, to: october)! }

    r.record("elapsedDays", elapsedDays)
    r.record("reportedMonthLength", calendar.range(of: .day, in: .month, for: october)!.count)
    r.record("endDayLabels", ends.map { calendar.component(.day, from: $0) })

    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.month, .day]
    formatter.referenceDate = start
    for collapse in [false, true] {
        formatter.collapsesLargestUnit = collapse
        let texts = ends.map { end in formatter.string(from: end.timeIntervalSince(start)) }
        r.record(collapse ? "collapsed" : "uncollapsed", texts)
    }
}
