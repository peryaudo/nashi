// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_localized_string_for_script_code(_ r: Recorder) {
    let receivers: [String] = ["en_US", "fr_FR", "ja_JP", "en_US_POSIX", ""]
    let inputs: [String] = ["Hans", "Hant", "Latn", "Zzzz", "", "Cyrl", "Arab", "latn", "ABC"]
    for rc in receivers {
        let l = Locale(identifier: rc)
        for s in inputs {
            r.record("r:" + rc + "|i:" + s, l.localizedString(forScriptCode: s))
        }
    }
}
