// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_singleton(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("angstrom", sc("\u{212B}".precomposedStringWithCanonicalMapping))
    r.record("ohm", sc("\u{2126}".precomposedStringWithCanonicalMapping))
}
