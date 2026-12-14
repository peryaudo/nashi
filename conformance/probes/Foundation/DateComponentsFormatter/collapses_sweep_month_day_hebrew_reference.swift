// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_collapses_sweep_month_day_hebrew_reference(_ r: Recorder) {
    var calendar = Calendar(identifier: .hebrew)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.month, .day]

    for month in [1, 2, 4, 5] {
        for day in [1, 15] {
            let reference = calendar.date(from: DateComponents(year: 5784, month: month, day: day))!
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: reference)!
            let key = String(month) + "_" + String(day)
            r.record(key + "_monthLengths", [reference, nextMonth].map {
                calendar.range(of: .day, in: .month, for: $0)!.count
            })
            f.referenceDate = reference
            for collapse in [false, true] {
                f.collapsesLargestUnit = collapse
                let mode = collapse ? "_collapsed" : "_uncollapsed"
                r.record(key + mode, (25...65).map { days in
                    f.string(from: TimeInterval(days * 86_400))
                })
            }
        }
    }
}
