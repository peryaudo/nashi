// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_equivalence_other(_ r: Recorder) {
    let ids: [String] = ["fr", "fr-FR", "fr-CA", "pt-BR", "pt-PT", "es-419", "es-MX"]
    for a in ids {
        for b in ids {
            let x = Locale.Language(identifier: a)
            let y = Locale.Language(identifier: b)
            r.record("a:" + a + "|b:" + b, [x.isEquivalent(to: y), x.hasCommonParent(with: y)])
        }
    }
}
