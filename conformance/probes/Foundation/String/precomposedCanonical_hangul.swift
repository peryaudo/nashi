// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_hangul(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("\u{1112}\u{1161}\u{11AB}".precomposedStringWithCanonicalMapping))
    r.record("leadVowel", sc("\u{1100}\u{1161}".precomposedStringWithCanonicalMapping))
}
