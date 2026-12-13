// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_language_identifier_scripts_by_region_other(_ r: Recorder) {
    for s in ["sd_Deva_IN", "sd_Arab_PK", "az_Cyrl_RU", "sr_Latn_BA", "zh_Hant_SG", "zh_Hans_MO"] {
        let n = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [n.languageIdentifier, "\(n.scriptCode ?? "nil")"])
    }
}
