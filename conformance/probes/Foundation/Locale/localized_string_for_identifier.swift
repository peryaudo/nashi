// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_localized_string_for_identifier(_ r: Recorder) {
    let receivers: [String] = ["en_US", "fr_FR", "ja_JP", "en_US_POSIX", ""]
    let inputs: [String] = ["fr_FR", "es", "en_XX", "en_US@calendar=japanese", "zh-Hant-HK", "en-US-u-nu-arab", "sr_Latn_RS", "", "en_US_POSIX", "pt_BR"]
    for rc in receivers {
        let l = Locale(identifier: rc)
        for s in inputs {
            r.record("r:" + rc + "|i:" + s, l.localizedString(forIdentifier: s))
        }
    }
}
