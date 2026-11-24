// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_hangul_trailing_only(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("\u{AC00}\u{11A8}".precomposedStringWithCanonicalMapping))
}
