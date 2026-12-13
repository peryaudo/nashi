// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_locale_turkic_slice(_ r: Recorder) {
    let whole = "\u{1F600}II\u{307}!"
    let a = whole.index(whole.startIndex, offsetBy: 1)
    let b = whole.index(whole.startIndex, offsetBy: 3)
    let slice = whole[a..<b]
    for id in ["trv_TW", "azb_IR"] {
        let f = slice.folding(options: .caseInsensitive, locale: Locale(identifier: id))
        r.record("fold_" + id, f.unicodeScalars.map { Int($0.value) })
        let rg = slice.range(of: "\u{131}i", options: .caseInsensitive, range: nil, locale: Locale(identifier: id))
        r.record("range_" + id, rg.map { [$0.lowerBound.utf16Offset(in: whole), $0.upperBound.utf16Offset(in: whole)] })
    }
}
