// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_components_to_locale(_ r: Recorder) {
    var c1 = Locale.Components(identifier: "en_US")
    r.record("fromIdentifier", Locale(components: c1).identifier)
    c1.firstDayOfWeek = .monday
    c1.hourCycle = .zeroToTwentyThree
    r.record("overrides", Locale(components: c1).identifier)
    r.record("overridesValues", ["\(Locale(components: c1).firstDayOfWeek)", "\(Locale(components: c1).hourCycle)"])
    var c2 = Locale.Components(locale: Locale(identifier: "fr_FR"))
    c2.currency = "usd"
    r.record("localeChanged", Locale(components: c2).identifier)
    r.record("localeChangedCurrency", Locale(components: c2).currency?.identifier)
    var c3 = Locale.Components(languageCode: "en", languageRegion: "GB")
    c3.region = "US"
    let l3 = Locale(components: c3)
    r.record("regionOverride", l3.identifier)
    r.record("regionOverrideValues", [l3.currency?.identifier ?? "nil", l3.measurementSystem.identifier, l3.region?.identifier ?? "nil", l3.language.region?.identifier ?? "nil"])
    let empty = Locale.Components(identifier: "")
    r.record("empty", Locale(components: empty).identifier)
    r.record("equalSame", Locale.Components(identifier: "en_US") == Locale.Components(identifier: "en_US"))
    r.record("equalChanged", c1 == Locale.Components(identifier: "en_US"))
}
