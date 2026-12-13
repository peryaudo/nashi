// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_normalization_hangul_compat_variant(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("decomposeLV", sc("\u{D55C}\u{AE00}".decomposedStringWithCanonicalMapping))
    r.record("composeLV", sc("\u{1112}\u{1161}".precomposedStringWithCanonicalMapping))
    r.record("composeLVT", sc("\u{1112}\u{1161}\u{11AB}".precomposedStringWithCanonicalMapping))
    r.record("trailingOnly", sc("\u{D55C}\u{11AB}".precomposedStringWithCanonicalMapping))
    r.record("greek", sc("\u{1F80}".decomposedStringWithCanonicalMapping))
    r.record("compatKana", sc("\u{FF76}\u{FF9E}".precomposedStringWithCompatibilityMapping))
    r.record("compatUnit", sc("\u{338F}\u{2121}".decomposedStringWithCompatibilityMapping))
    r.record("compatTM", sc("\u{2122}".precomposedStringWithCompatibilityMapping))
}
