// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_fraction(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(identifier: "UTC") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    let date = Date(timeIntervalSinceReferenceDate: 59.5)
    r.record("description", date.description(with: Locale(identifier: "en_US")))
}
