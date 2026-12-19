// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_byAdding_value_months_across_century(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = cal.date(from: DateComponents(year: 2104, month: 2, day: 29, hour: 12))!
    for months in [72, 24] {
        let result = cal.date(byAdding: .month, value: -months, to: date)
        let components = result.map { cal.dateComponents([.year, .month, .day], from: $0) }
        r.record("minus_\(months)_year", components?.year)
        r.record("minus_\(months)_month", components?.month)
        r.record("minus_\(months)_day", components?.day)
    }
}
