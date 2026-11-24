// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCompatibility_superscript_fraction(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("superscript", sc("x\u{B2}".precomposedStringWithCompatibilityMapping))
    r.record("fraction", sc("\u{BD}".precomposedStringWithCompatibilityMapping))
}
