// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_decomposedCanonical_two_marks_order(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("reorder", sc("o\u{301}\u{323}".decomposedStringWithCanonicalMapping))
    r.record("precomposedBelow", sc("\u{1EAD}".decomposedStringWithCanonicalMapping))
}
