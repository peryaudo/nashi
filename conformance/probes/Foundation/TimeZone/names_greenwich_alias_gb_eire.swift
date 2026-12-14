// SPDX-License-Identifier: Apache-2.0
// U48: whether the alias GB-Eire has the same names as Europe/London.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_names_greenwich_alias_gb_eire(_ r: Recorder) {
    let styles: [TimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    let identifiers = ["GB-Eire", "Europe/London"]
    let locales: [(String, Locale?)] = [("en_GB", Locale(identifier: "en_GB")), ("fr_FR", Locale(identifier: "fr_FR")), ("ja_JP", Locale(identifier: "ja_JP")), ("es_ES", Locale(identifier: "es_ES")), ("de_DE", Locale(identifier: "de_DE")), ("ar_EG", Locale(identifier: "ar_EG")), ("en_US_POSIX", Locale(identifier: "en_US_POSIX")), ("nil", nil)]
    for identifier in identifiers {
        let zone = TimeZone(identifier: identifier)
        r.record("\(identifier).known", zone != nil)
        guard let zone else { continue }
        for (localeName, locale) in locales {
            r.record("\(identifier).\(localeName)", styles.map { zone.localizedName(for: $0, locale: locale) })
        }
    }
}
