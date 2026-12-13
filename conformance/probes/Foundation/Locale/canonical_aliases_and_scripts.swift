// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_aliases_and_scripts(_ r: Recorder) {
    let inputs: [String] = ["no", "no_SE", "iw_US", "en_Latn_GB", "sr_Cyrl_RS", "iw", "no_NO_NY"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
    }
    let comps: [(String, String?, String?)] = [("en", "Latn", "GB"), ("sr", "Cyrl", "RS"), ("iw", nil, "US"), ("no", nil, "SE")]
    for (l, sc, rg) in comps {
        let loc = Locale(languageComponents: Locale.Language.Components(languageCode: Locale.LanguageCode(l), script: sc.map { Locale.Script($0) }, region: rg.map { Locale.Region($0) }))
        r.record("k:" + l + "/" + (sc ?? "-") + "/" + (rg ?? "-"), loc.identifier)
    }
}
