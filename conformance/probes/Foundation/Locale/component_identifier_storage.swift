// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_component_identifier_storage(_ r: Recorder) {
    let inputs: [String] = ["EN", "en", "latn", "us", "USD", "usd", "POSIX", "metric", "ussystem", "UK", "", "Latn", "US"]
    for s in inputs {
        r.record("i:" + s, [Locale.LanguageCode(s).identifier, Locale.Script(s).identifier, Locale.Region(s).identifier, Locale.Currency(s).identifier, Locale.Variant(s).identifier, Locale.Subdivision(s).identifier, Locale.Collation(s).identifier, Locale.NumberingSystem(s).identifier, Locale.MeasurementSystem(s).identifier])
    }
}
