// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_zone_changes_text(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let utc = TimeZone(identifier: "UTC"), let tokyo = TimeZone(identifier: "Asia/Tokyo") else {
        r.record("zone", "missing")
        return
    }
    let date = Date(timeIntervalSinceReferenceDate: 0)
    let locale = Locale(identifier: "en_US")
    NSTimeZone.default = utc
    let inUTC = date.description(with: locale)
    NSTimeZone.default = tokyo
    let inTokyo = date.description(with: locale)
    r.record("sameText", inUTC == inTokyo)
    r.record("inTokyo", inTokyo)
}
