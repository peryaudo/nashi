// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_keyword_numbers(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(identifier: "UTC") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    let date = Date(timeIntervalSinceReferenceDate: 49530)
    r.record("plain", date.description(with: Locale(identifier: "en_US")))
    r.record("keyword", date.description(with: Locale(identifier: "en_US@numbers=arab")))
}
