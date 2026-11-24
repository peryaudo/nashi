// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_composition_exclusion(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("devanagari", sc("\u{958}".precomposedStringWithCanonicalMapping))
    r.record("pair", sc("\u{915}\u{93C}".precomposedStringWithCanonicalMapping))
}
