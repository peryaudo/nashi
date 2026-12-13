// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_components_from_identifier_other(_ r: Recorder) {
    let inputs: [String] = ["de_DE@collation=phonebook", "pt-BR", "en"]
    for s in inputs {
        r.record("i:" + s, Locale.components(fromIdentifier: s))
    }
}
