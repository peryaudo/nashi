// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_locale_turkic_codes(_ r: Recorder) {
    for id in ["tr", "trv_TW", "azb_IR", "az", "az_Latn_AZ", "tk"] {
        let f = "I".folding(options: .caseInsensitive, locale: Locale(identifier: id))
        r.record(id, f.unicodeScalars.map { String($0.value, radix: 16) })
    }
}
