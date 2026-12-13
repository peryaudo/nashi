// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_aliases_and_scripts_other(_ r: Recorder) {
    let inputs: [String] = ["in", "in_ID", "ji_US", "he_IL", "nb_NO", "tl_PH", "zh_Hans_CN", "ru_Cyrl_RU", "ja_Jpan_JP", "sr_Latn_RS", "de_Latn_DE", "uz_Arab_AF"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
    }
    let comps: [(String, String?, String?)] = [("ja", "Jpan", "JP"), ("sr", "Latn", "RS"), ("in", nil, "ID"), ("ru", "Cyrl", "RU")]
    for (l, sc, rg) in comps {
        let loc = Locale(languageComponents: Locale.Language.Components(languageCode: Locale.LanguageCode(l), script: sc.map { Locale.Script($0) }, region: rg.map { Locale.Region($0) }))
        r.record("k:" + l + "/" + (sc ?? "-") + "/" + (rg ?? "-"), loc.identifier)
    }
}
