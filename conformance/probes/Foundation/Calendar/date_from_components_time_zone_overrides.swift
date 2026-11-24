// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_date_from_components_time_zone_overrides(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let result = cal.date(from: DateComponents(timeZone: TimeZone(identifier: "Asia/Tokyo")!, year: 2025, month: 6, day: 15))
    r.record("date", result?.timeIntervalSinceReferenceDate)
}
