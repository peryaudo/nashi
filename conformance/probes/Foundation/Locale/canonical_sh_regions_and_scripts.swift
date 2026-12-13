// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_sh_regions_and_scripts(_ r: Recorder) {
    let inputs: [String] = ["sh_ME", "sh_XK", "sh_CS", "sh_YU", "sh_US", "sh_Latn", "sh_Cyrl", "sh_Latn_RS", "sh-Latn-RS", "sh_Cyrl_RS", "sh_Latn_BA", "sh-Cyrl-BA"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
        r.record("nc:" + s, NSLocale.canonicalLocaleIdentifier(from: s))
        r.record("nl:" + s, NSLocale.canonicalLanguageIdentifier(from: s))
    }
}
