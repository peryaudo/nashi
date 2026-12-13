// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCompatibility_compatibility_then_canonical(_ r: Recorder) {
    func sc(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
    r.record("digraph", sc("\u{1C4}".precomposedStringWithCompatibilityMapping))
    r.record("dialytikaTonos", sc("\u{385}".precomposedStringWithCompatibilityMapping))
}
