// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_before_gregorian(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let utc = TimeZone(identifier: "UTC") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = utc
    // 1500-02-20 of description_before_gregorian, and the second before and at the cutover.
    let locale = Locale(identifier: "en_US")
    let instants: [Double] = [-15804979200, -13197600001, -13197600000]
    r.record("descriptions", instants.map { Date(timeIntervalSinceReferenceDate: $0).description(with: locale) })
}
