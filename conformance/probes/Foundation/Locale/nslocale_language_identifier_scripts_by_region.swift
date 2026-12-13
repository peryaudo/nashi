// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_language_identifier_scripts_by_region(_ r: Recorder) {
    for s in ["pa_Guru_IN", "pa_Arab_IN", "pa-Arab-PK", "pa_Guru_PK", "az_Arab_IR", "az-Arab-IR", "az_Latn_IR", "az_Latn_AZ", "sr_Latn_ME", "sr_Cyrl_ME", "sr_Cyrl_BA", "uz_Latn_AF", "uz_Cyrl_UZ", "uz_Latn_UZ", "zh_Hans_CN", "zh-Hans-CN", "zh_Hant_MO", "zh_Hans_TW", "zh_Hant_CN"] {
        let n = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [n.languageIdentifier, "\(n.scriptCode ?? "nil")"])
    }
}
