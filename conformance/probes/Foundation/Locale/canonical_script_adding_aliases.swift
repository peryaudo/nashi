// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_script_adding_aliases(_ r: Recorder) {
    let inputs: [String] = ["sh", "sh_RS", "sh-RS", "sh_BA", "mo", "mo_MD", "in_SG", "jw_ID", "tl", "cmn_TW"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
        r.record("nc:" + s, NSLocale.canonicalLocaleIdentifier(from: s))
        r.record("nl:" + s, NSLocale.canonicalLanguageIdentifier(from: s))
    }
}
