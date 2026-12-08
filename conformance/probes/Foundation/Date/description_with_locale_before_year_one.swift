// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_before_year_one(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let utc = TimeZone(identifier: "UTC") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = utc
    // distantPast, the day before it, and -0003-01-03 of description_negative_year.
    let locale = Locale(identifier: "en_US")
    let instants: [Double] = [-63114076800, -63114163200, -63240134400]
    r.record("descriptions", instants.map { Date(timeIntervalSinceReferenceDate: $0).description(with: locale) })
}
