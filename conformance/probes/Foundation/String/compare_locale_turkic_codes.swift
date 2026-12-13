// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_turkic_codes(_ r: Recorder) {
    for id in ["tr", "trv_TW", "azb_IR", "az", "tk", "en_US"] {
        let c = "I".compare("\u{131}", options: .caseInsensitive, range: nil, locale: Locale(identifier: id))
        r.record(id, c.rawValue)
    }
}
