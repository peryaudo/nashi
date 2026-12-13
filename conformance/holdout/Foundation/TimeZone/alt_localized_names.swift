// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_localized_names(_ r: Recorder) {
    let styles: [NSTimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    for identifier in ["America/Chicago", "Europe/Berlin", "Asia/Kathmandu", "GMT"] {
        let zone = TimeZone(identifier: identifier)!
        let object = NSTimeZone(name: identifier)!
        for localeName in ["es_ES", "zh_CN", "en_AU"] {
            let locale = Locale(identifier: localeName)
            r.record("\(identifier).\(localeName)", styles.map { zone.localizedName(for: $0, locale: locale) })
            r.record("class.\(identifier).\(localeName)", styles.map { object.localizedName($0, locale: locale) })
        }
    }
}
