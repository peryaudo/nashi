// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_ja_tokyo(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(identifier: "Asia/Tokyo") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    let date = Date(timeIntervalSinceReferenceDate: 613917296)
    r.record("description", date.description(with: Locale(identifier: "ja_JP")))
}
