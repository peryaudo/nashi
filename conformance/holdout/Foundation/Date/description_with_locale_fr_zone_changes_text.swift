// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_fr_zone_changes_text(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let paris = TimeZone(identifier: "Europe/Paris"), let sydney = TimeZone(identifier: "Australia/Sydney") else {
        r.record("zone", "missing")
        return
    }
    let date = Date(timeIntervalSinceReferenceDate: 730900800)
    let locale = Locale(identifier: "fr_FR")
    NSTimeZone.default = paris
    let inParis = date.description(with: locale)
    NSTimeZone.default = sydney
    let inSydney = date.description(with: locale)
    r.record("sameText", inParis == inSydney)
    r.record("inParis", inParis)
    r.record("inSydney", inSydney)
}
