// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_year_hour_boundary_remainders(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let start = calendar.date(from: DateComponents(year: 2001, month: 1, day: 1))!
    let first = calendar.date(byAdding: .year, value: 1, to: start)!
    let second = calendar.date(byAdding: .year, value: 2, to: start)!
    let formatter = DateComponentsFormatter()
    formatter.calendar = calendar
    formatter.referenceDate = start
    formatter.unitsStyle = .abbreviated
    formatter.allowedUnits = [.year, .hour]

    let hours = Array(0...24)
    r.record("hours", hours)
    for (key, boundary, direction) in [("opening", first, 1), ("closing", second, -1)] {
        for collapse in [false, true] {
            formatter.collapsesLargestUnit = collapse
            let texts = hours.map { hour in
                let end = calendar.date(byAdding: .hour, value: direction * hour, to: boundary)!
                return formatter.string(from: end.timeIntervalSince(start))
            }
            r.record(key + (collapse ? "_collapsed" : "_uncollapsed"), texts)
        }
    }
}
