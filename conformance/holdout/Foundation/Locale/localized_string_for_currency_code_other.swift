// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_localized_string_for_currency_code_other(_ r: Recorder) {
    let receivers: [String] = ["de_DE", "zh-Hant-HK", "en_GB"]
    let inputs: [String] = ["CHF", "AUD", "BTC", "INR"]
    for rc in receivers {
        let l = Locale(identifier: rc)
        for s in inputs {
            r.record("r:" + rc + "|i:" + s, l.localizedString(forCurrencyCode: s))
        }
    }
}
