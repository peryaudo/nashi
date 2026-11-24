// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_differs_from_plain(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(identifier: "UTC") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    let date = Date(timeIntervalSinceReferenceDate: 613917296)
    let localized = date.description(with: Locale(identifier: "en_US"))
    r.record("sameAsDescription", localized == date.description)
    r.record("sameAsNilLocale", localized == date.description(with: nil))
}
