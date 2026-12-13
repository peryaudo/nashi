// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_localized_string_for_region_code_other(_ r: Recorder) {
    let receivers: [String] = ["de_DE", "zh-Hant-HK", "en_GB"]
    let inputs: [String] = ["DE", "BR", "CN", "EU", "UN"]
    for rc in receivers {
        let l = Locale(identifier: rc)
        for s in inputs {
            r.record("r:" + rc + "|i:" + s, l.localizedString(forRegionCode: s))
        }
    }
}
