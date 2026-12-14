// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_hebrew_month_day_5782_offset_12(_ r: Recorder) {
    var calendar = Calendar(identifier: .hebrew)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.month, .day]

    let yearStart = calendar.date(from: DateComponents(year: 5782, month: 1, day: 1))!
    let monthStart = calendar.date(byAdding: .month, value: 12, to: yearStart)!
    let referenceDays = calendar.range(of: .day, in: .month, for: monthStart)!
    r.record("referenceMonth", calendar.component(.month, from: monthStart))
    for day in referenceDays {
        let start = calendar.date(byAdding: .day, value: day - referenceDays.lowerBound, to: monthStart)!
        let first = calendar.date(byAdding: .month, value: 1, to: start)!
        let sequential = calendar.date(byAdding: .month, value: 1, to: first)!
        let direct = calendar.date(byAdding: .month, value: 2, to: start)!
        let boundaries = [first, sequential, direct].map {
            calendar.dateComponents([.day], from: start, to: $0).day!
        }
        let days = boundaries[0]...max(boundaries[1], boundaries[2])
        let ends = days.map { calendar.date(byAdding: .day, value: $0, to: start)! }
        let monthLengths = ends.map { calendar.range(of: .day, in: .month, for: $0)!.count }
        let prefix = "day_" + String(day)
        r.record(prefix + "_boundaryDays", boundaries)
        r.record(prefix + "_endMonthLengths", monthLengths)
        formatter.referenceDate = start
        for collapse in [false, true] {
            formatter.collapsesLargestUnit = collapse
            let texts = ends.map { formatter.string(from: $0.timeIntervalSince(start)) }
            r.record(prefix + (collapse ? "_collapsed" : "_uncollapsed"), texts)
        }
    }
}
