// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_five_digit_year(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let utc = TimeZone(identifier: "UTC") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = utc
    // The last second of 9999 and the first of 10000.
    let locale = Locale(identifier: "en_US")
    let instants: [Double] = [252423993599, 252423993600]
    r.record("descriptions", instants.map { Date(timeIntervalSinceReferenceDate: $0).description(with: locale) })
}
