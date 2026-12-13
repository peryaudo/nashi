// SPDX-License-Identifier: Apache-2.0
// U45: names, outside en_US, of the zones that can be in Greenwich Mean Time for part of the year.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_names_greenwich_standard_zones(_ r: Recorder) {
    let styles: [TimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    let identifiers = ["Antarctica/Troll", "Europe/Dublin", "Europe/Guernsey", "Europe/Isle_of_Man", "Europe/Jersey", "Europe/London", "Europe/Belfast", "Eire", "GB"]
    let locales: [(String, Locale?)] = [("en_GB", Locale(identifier: "en_GB")), ("fr_FR", Locale(identifier: "fr_FR")), ("ja_JP", Locale(identifier: "ja_JP")), ("nil", nil)]
    for identifier in identifiers {
        let zone = TimeZone(identifier: identifier)
        r.record("\(identifier).known", zone != nil)
        guard let zone else { continue }
        for (localeName, locale) in locales {
            r.record("\(identifier).\(localeName)", styles.map { zone.localizedName(for: $0, locale: locale) })
        }
    }
}
