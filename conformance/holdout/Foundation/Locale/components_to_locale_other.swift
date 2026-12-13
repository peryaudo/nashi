// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_components_to_locale_other(_ r: Recorder) {
    var c1 = Locale.Components(identifier: "de_DE")
    c1.calendar = .buddhist
    c1.numberingSystem = "thai"
    c1.collation = .searchRules
    r.record("keys", Locale(components: c1).identifier)
    var c2 = Locale.Components(languageCode: "ja", script: "Jpan", languageRegion: "JP")
    c2.measurementSystem = .us
    c2.timeZone = TimeZone(identifier: "Asia/Tokyo")
    r.record("ja", Locale(components: c2).identifier)
    r.record("jaMeasurement", Locale(components: c2).measurementSystem.identifier)
    r.record("languageOnly", Locale(languageCode: "fr", script: nil, languageRegion: "CA").identifier)
    r.record("languageComponents", Locale(languageComponents: Locale.Language.Components(languageCode: "pt", script: nil, region: "BR")).identifier)
}
