// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_localized_string_for_identifier_other(_ r: Recorder) {
    let receivers: [String] = ["de_DE", "zh-Hant-HK", "en_GB"]
    let inputs: [String] = ["de_AT", "es_419", "zh_Hans_CN", "en_GB@currency=EUR"]
    for rc in receivers {
        let l = Locale(identifier: rc)
        for s in inputs {
            r.record("r:" + rc + "|i:" + s, l.localizedString(forIdentifier: s))
        }
    }
}
