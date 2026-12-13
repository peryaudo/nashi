// SPDX-License-Identifier: Apache-2.0
// U11: zones of constant offset.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_names_zero_zones(_ r: Recorder) {
    let styles: [NSTimeZone.NameStyle] = [NSTimeZone.NameStyle.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    for identifier in ["GMT", "UTC", "GMT+0530"] {
        let zone = NSTimeZone(name: identifier)!
        let value = TimeZone(identifier: identifier)!
        let locale: Locale? = Locale(identifier: "en_US")
        let names = styles.map { zone.localizedName($0, locale: locale) }
        r.record("\(identifier).names", names)
        r.record("\(identifier).sameAsStruct", names == styles.map { value.localizedName(for: $0, locale: locale) })
    }
}
