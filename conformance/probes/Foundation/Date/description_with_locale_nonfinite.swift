// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_nonfinite(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let utc = TimeZone(identifier: "UTC") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = utc
    let locale = Locale(identifier: "en_US")
    let values: [Double] = [.nan, .infinity, -.infinity]
    r.record("descriptions", values.map { Date(timeIntervalSinceReferenceDate: $0).description(with: locale) })
}
