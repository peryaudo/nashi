// SPDX-License-Identifier: Apache-2.0
// U47: names, in Spanish, German, Arabic and POSIX locales, of the zones that can be in Greenwich Mean Time.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_names_greenwich_zones_more_locales(_ r: Recorder) {
    let styles: [TimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    let identifiers = ["Antarctica/Troll", "Europe/Dublin", "Europe/Guernsey", "Europe/Isle_of_Man", "Europe/Jersey", "Europe/London", "Europe/Belfast", "Eire", "GB"]
    let locales = ["es_ES", "de_DE", "ar_EG", "en_US_POSIX"]
    for identifier in identifiers {
        let zone = TimeZone(identifier: identifier)
        r.record("\(identifier).known", zone != nil)
        guard let zone else { continue }
        for localeName in locales {
            let locale = Locale(identifier: localeName)
            r.record("\(identifier).\(localeName)", styles.map { zone.localizedName(for: $0, locale: locale) })
        }
    }
}
