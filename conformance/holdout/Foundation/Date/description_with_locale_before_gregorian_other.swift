// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_before_gregorian_other(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let utc = TimeZone(identifier: "UTC") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = utc
    // The Julian 1 January 1200 and 1 June 1582.
    let locale = Locale(identifier: "en_US")
    let instants: [Double] = [-25276579200, -13208486400]
    r.record("descriptions", instants.map { Date(timeIntervalSinceReferenceDate: $0).description(with: locale) })
}
