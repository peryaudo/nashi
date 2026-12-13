// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_two_marks_order(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("belowFirst", sc("a\u{323}\u{306}".precomposedStringWithCanonicalMapping))
    r.record("aboveFirst", sc("a\u{306}\u{323}".precomposedStringWithCanonicalMapping))
    r.record("uTwoMarks", sc("u\u{31B}\u{301}".precomposedStringWithCanonicalMapping))
}
