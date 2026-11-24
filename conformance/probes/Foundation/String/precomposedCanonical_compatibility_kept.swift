// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_compatibility_kept(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("ligature", sc("\u{FB01}".precomposedStringWithCanonicalMapping))
    r.record("fullwidth", sc("\u{FF21}".precomposedStringWithCanonicalMapping))
}
