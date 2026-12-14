// SPDX-License-Identifier: Apache-2.0
// U49: en_US_POSIX names in six styles of every known identifier (part of the domain).
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_names_en_us_posix_remaining(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let styles: [TimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    for identifier in TimeZone.knownTimeZoneIdentifiers where !["Africa/", "America/", "Antarctica/", "Arctic/", "Atlantic/", "Asia/", "Australia/", "Europe/"].contains(where: { identifier.hasPrefix($0) }) {
        let zone = TimeZone(identifier: identifier)!
        r.record(identifier, styles.map { zone.localizedName(for: $0, locale: locale) })
    }
    r.record("done", true)
}
