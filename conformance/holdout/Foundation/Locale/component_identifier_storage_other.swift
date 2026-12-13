// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_component_identifier_storage_other(_ r: Recorder) {
    let inputs: [String] = ["Fr", "hant", "jp", "Eur", "ussystem", "ABC"]
    for s in inputs {
        r.record("i:" + s, [Locale.LanguageCode(s).identifier, Locale.Script(s).identifier, Locale.Region(s).identifier, Locale.Currency(s).identifier, Locale.Variant(s).identifier])
    }
}
