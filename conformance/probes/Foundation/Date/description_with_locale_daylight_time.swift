// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_daylight_time(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(identifier: "America/New_York") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    let summer = Date(timeIntervalSinceReferenceDate: 647107200)
    let winter = Date(timeIntervalSinceReferenceDate: 632395800)
    r.record("summer", summer.description(with: Locale(identifier: "en_US")))
    r.record("winter", winter.description(with: Locale(identifier: "en_US")))
}
