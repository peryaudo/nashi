// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_language_identifier_separators_other(_ r: Recorder) {
    for s in ["sr_Cyrl_RS", "sr-Cyrl-RS", "pa_Guru_PK", "pa-Guru-PK", "az_Latn_AZ", "az-Latn-AZ", "zh_Hant_MO", "zh-Hant-MO"] {
        let n = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [n.languageIdentifier, "\(n.scriptCode ?? "nil")"])
    }
}
