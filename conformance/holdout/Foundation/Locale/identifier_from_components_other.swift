// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_identifier_from_components_other(_ r: Recorder) {
    let dicts: [[String: String]] = [
        ["kCFLocaleLanguageCodeKey": "fr", "kCFLocaleCountryCodeKey": "CA"],
        ["kCFLocaleLanguageCodeKey": "sr", "kCFLocaleScriptCodeKey": "Latn"],
        ["kCFLocaleCountryCodeKey": "US"],
    ]
    for (i, d) in dicts.enumerated() {
        r.record("d\(i)", Locale.identifier(fromComponents: d))
    }
}
