// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_legacy_further_combinations(_ r: Recorder) {
    let inputs: [String] = ["sh-Cyrl-CS", "sh_Cyrl_CS", "sh-Latn-CS", "no-Latn-NO", "no-Cyrl-NO", "id-Latn-SG", "id_Latn_SG", "id-Latn-ID", "iw-Latn-IL", "tl-Latn-PH", "jw-Latn-SG", "mo-Latn-RO"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
        r.record("nc:" + s, NSLocale.canonicalLocaleIdentifier(from: s))
        r.record("nl:" + s, NSLocale.canonicalLanguageIdentifier(from: s))
    }
}
