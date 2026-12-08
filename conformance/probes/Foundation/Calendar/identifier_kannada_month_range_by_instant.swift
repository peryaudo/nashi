// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_kannada_month_range_by_instant(_ r: Recorder) {
    var cal = Calendar(identifier: .kannada)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let dates: [(String, Double)] = [
        ("2025_01_15", 758635200), ("2025_09_15", 779630400), ("2026_03_15", 795268800)
    ]
    for (k, t) in dates {
        let m = cal.range(of: .month, in: .year, for: Date(timeIntervalSinceReferenceDate: t))
        r.record("lower_\(k)", m?.lowerBound)
        r.record("upper_\(k)", m?.upperBound)
    }
}
