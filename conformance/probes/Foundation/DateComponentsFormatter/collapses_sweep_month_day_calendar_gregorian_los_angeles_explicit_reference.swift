// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_sweep_month_day_calendar_gregorian_los_angeles_explicit_reference(_ r: Recorder) {
    let zone = TimeZone(identifier: "America/Los_Angeles")!
    let locale = Locale(identifier: "en_US")
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.locale = locale
    gregorian.timeZone = zone
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.month, .day]

    let references: [(Int, Int, Int)] = [(2023, 1, 31), (2024, 2, 29), (2024, 3, 15), (2024, 4, 1), (2024, 5, 31), (2024, 6, 30), (2024, 7, 31), (2024, 8, 1), (2024, 9, 30), (2024, 10, 31), (2024, 11, 1), (2024, 12, 31)]
    for (year, month, day) in references {
        let start = gregorian.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
        formatter.referenceDate = start
        let first = calendar.date(byAdding: .month, value: 1, to: start)!
        let sequential = calendar.date(byAdding: .month, value: 1, to: first)!
        let direct = calendar.date(byAdding: .month, value: 2, to: start)!
        let boundaries = [first, sequential, direct].map {
            calendar.dateComponents([.day], from: start, to: $0).day!
        }
        let offsets = boundaries[0]...max(boundaries[1], boundaries[2])
        let ends = offsets.map { calendar.date(byAdding: .day, value: $0, to: start)! }
        let key = String(year) + "_" + String(month) + "_" + String(day)
        r.record(key + "_boundaryDays", boundaries)
        for collapse in [false, true] {
            formatter.collapsesLargestUnit = collapse
            let texts = ends.map { formatter.string(from: $0.timeIntervalSince(start)) }
            r.record(key + (collapse ? "_collapsed" : "_uncollapsed"), texts)
        }
    }
}
