// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_legacy_aliases_with_scripts(_ r: Recorder) {
    let inputs: [String] = ["mo_RO", "mo_Latn_MD", "mo_Cyrl_MD", "in_Latn_ID", "in-Latn-SG", "jw_Latn_ID", "jw_US", "tl_US", "tl_Latn_PH", "iw_Hebr_IL", "no_Latn_NO", "no-Latn-SE"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
        r.record("nc:" + s, NSLocale.canonicalLocaleIdentifier(from: s))
        r.record("nl:" + s, NSLocale.canonicalLanguageIdentifier(from: s))
    }
}
