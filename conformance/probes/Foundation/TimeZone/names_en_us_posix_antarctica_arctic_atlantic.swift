// SPDX-License-Identifier: Apache-2.0
// U49: en_US_POSIX names in six styles of every known identifier (part of the domain).
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_names_en_us_posix_antarctica_arctic_atlantic(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let styles: [TimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    for identifier in TimeZone.knownTimeZoneIdentifiers where identifier.hasPrefix("Antarctica/") || identifier.hasPrefix("Arctic/") || identifier.hasPrefix("Atlantic/") {
        let zone = TimeZone(identifier: identifier)!
        r.record(identifier, styles.map { zone.localizedName(for: $0, locale: locale) })
    }
    r.record("done", true)
}
