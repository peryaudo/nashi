// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_alias_variants_other(_ r: Recorder) {
    let inputs: [String] = ["sh_Latn_HR", "sh_AT", "cmn_SG", "cmn_MO", "cmn_Hant_SG", "mo_Latn_RO", "in_Latn_MY", "tl_Latn_US"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
        r.record("nc:" + s, NSLocale.canonicalLocaleIdentifier(from: s))
        r.record("nl:" + s, NSLocale.canonicalLanguageIdentifier(from: s))
    }
}
