// SPDX-License-Identifier: Apache-2.0
// U10: zones of constant offset.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_names_zero_and_offset_zones(_ r: Recorder) {
    let styles: [TimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    let zones: [(String, TimeZone)] = [
        ("GMT", TimeZone(identifier: "GMT")!),
        ("UTC", TimeZone(identifier: "UTC")!),
        ("identifier0530", TimeZone(identifier: "GMT+0530")!),
        ("seconds19800", TimeZone(secondsFromGMT: 19800)!),
    ]
    for (label, zone) in zones {
        for localeName in ["en_US", "ja_JP"] {
            let locale = Locale(identifier: localeName)
            r.record("\(label).\(localeName)", styles.map { zone.localizedName(for: $0, locale: locale) })
        }
        r.record("\(label).none", styles.map { zone.localizedName(for: $0, locale: nil) })
    }
}
