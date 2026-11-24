// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_en_gb_1970(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(identifier: "Europe/London") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    let date = Date(timeIntervalSince1970: 0)
    r.record("description", date.description(with: Locale(identifier: "en_GB")))
}
