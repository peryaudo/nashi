// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_canonical_equivalent(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let decomposedSeparator = "x|n\u{303}|y|\u{F1}|z".components(separatedBy: "\u{F1}")
    r.record("precomposedSeparator", decomposedSeparator.map { sc($0) })
    let precomposedSeparator = "x|\u{F1}|y|n\u{303}|z".components(separatedBy: "n\u{303}")
    r.record("decomposedSeparator", precomposedSeparator.map { sc($0) })
    r.record("markOnly", "ab\u{301}".components(separatedBy: "\u{301}").map { sc($0) })
}
