// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_hangul_syllable_trailing(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("withFinal", sc("\u{D55C}\u{11AB}".precomposedStringWithCanonicalMapping))
    r.record("noFinal", sc("\u{D55C}\u{11A8}".precomposedStringWithCanonicalMapping))
    r.record("jamoThenTrailing", sc("\u{1112}\u{1161}\u{11AB}\u{11A8}".precomposedStringWithCanonicalMapping))
    r.record("trailingAlone", sc("\u{11A8}".precomposedStringWithCanonicalMapping))
}
