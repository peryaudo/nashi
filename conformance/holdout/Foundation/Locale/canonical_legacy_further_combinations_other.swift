// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_legacy_further_combinations_other(_ r: Recorder) {
    let inputs: [String] = ["sh-Cyrl-YU", "sh_Latn_YU", "no_Latn_DK", "no-Latn-SJ", "id-Latn-MY", "iw-Hebr-US", "jw-Latn-ID", "mo-Cyrl-RO"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
        r.record("nc:" + s, NSLocale.canonicalLocaleIdentifier(from: s))
        r.record("nl:" + s, NSLocale.canonicalLanguageIdentifier(from: s))
    }
}
