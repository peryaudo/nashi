// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_scripts_by_region(_ r: Recorder) {
    let inputs: [String] = ["pa_Guru_IN", "pa_Arab_IN", "pa-Arab-PK", "az_Arab_IR", "az_Latn_IR", "sr_Latn_ME", "sr_Cyrl_ME", "uz_Latn_AF", "uz_Cyrl_UZ", "zh_Hans_CN", "zh_Hant_MO", "zh_Hans_TW", "zh_Hant_CN"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
        r.record("nc:" + s, NSLocale.canonicalLocaleIdentifier(from: s))
        r.record("nl:" + s, NSLocale.canonicalLanguageIdentifier(from: s))
    }
}
