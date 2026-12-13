// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_locale_turkic_codes(_ r: Recorder) {
    let text = "I"
    for id in ["tr", "trv_TW", "azb_IR", "az", "tk", "en_US"] {
        let rg = text.range(of: "\u{131}", options: .caseInsensitive, range: nil, locale: Locale(identifier: id))
        r.record(id, rg.map { [$0.lowerBound.utf16Offset(in: text), $0.upperBound.utf16Offset(in: text)] })
    }
}
