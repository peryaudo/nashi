// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_literal(_ r: Recorder) {
    let a = "a\u{E4}b"
    for id in ["de_DE", "sv_SE"] {
        r.record(id, a.compare("az", options: .literal, range: nil, locale: Locale(identifier: id)).rawValue)
    }
    r.record("composedVsDecomposed", "\u{E4}".compare("a\u{308}", options: .literal, range: nil, locale: Locale(identifier: "de_DE")).rawValue)
    r.record("composedVsDecomposedNonLiteral", "\u{E4}".compare("a\u{308}", options: [], range: nil, locale: Locale(identifier: "de_DE")).rawValue)
}
