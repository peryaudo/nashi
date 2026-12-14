// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_hebrew_consecutive_long_months(_ r: Recorder) {
    var calendar = Calendar(identifier: .hebrew)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.month, .day]

    let elapsedDays = Array(28...34) + Array(55...61)
    r.record("elapsedDays", elapsedDays)
    for year in [5782, 5783, 5784] {
        let yearStart = calendar.date(from: DateComponents(year: year, month: 1, day: 1))!
        let monthCount = calendar.dateComponents([.month], from: yearStart,
            to: calendar.date(byAdding: .year, value: 1, to: yearStart)!).month!
        r.record(String(year) + "_monthCount", monthCount)

        for offset in 0..<monthCount {
            let monthStart = calendar.date(byAdding: .month, value: offset, to: yearStart)!
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: monthStart)!
            let lengths = [monthStart, nextMonth].map {
                calendar.range(of: .day, in: .month, for: $0)!.count
            }
            guard lengths == [30, 30] else { continue }

            let month = calendar.component(.month, from: monthStart)
            let pairKey = String(year) + "_" + String(month)
            r.record(pairKey + "_monthLengths", lengths)
            for day in [1, 2, 7, 14, 15, 16, 21, 28, 29, 30] {
                formatter.referenceDate = calendar.date(byAdding: .day, value: day - 1, to: monthStart)!
                for collapse in [false, true] {
                    formatter.collapsesLargestUnit = collapse
                    let mode = collapse ? "_collapsed" : "_uncollapsed"
                    r.record(pairKey + "_" + String(day) + mode, elapsedDays.map { days in
                        formatter.string(from: TimeInterval(days * 86_400))
                    })
                }
            }
        }
    }
}
