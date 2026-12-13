// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_component_literals_and_mutation(_ r: Recorder) {
    var lc: Locale.LanguageCode = "en"
    lc.identifier = "fr"
    r.record("languageCode", lc.identifier)
    var rg: Locale.Region = "US"
    rg.identifier = "GB"
    r.record("region", rg.identifier)
    var sc: Locale.Script = "Latn"
    sc.identifier = "Cyrl"
    r.record("script", sc.identifier)
    var cu: Locale.Currency = "usd"
    cu.identifier = "eur"
    r.record("currency", cu.identifier)
    var ms: Locale.MeasurementSystem = .metric
    ms.identifier = "ussystem"
    r.record("measurementSystem", ms.identifier)
    r.record("debugDescriptions", ["\(Locale.Region("US"))", Locale.Region("US").debugDescription, Locale.Currency("usd").debugDescription])
}
