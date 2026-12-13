// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_language_identifier_scripts_other(_ r: Recorder) {
    for s in ["sr_Cyrl_RS", "pa_Arab_PK", "az_Cyrl_AZ", "zh_Hans_SG", "ja_Jpan_JP"] {
        let n = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [n.languageIdentifier, n.languageCode, "\(n.scriptCode ?? "nil")", "\(n.regionCode ?? "nil")"])
    }
}
