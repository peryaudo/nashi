// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_decomposedCanonical_kelvin_and_ligature(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("kelvin", sc("\u{212A}".decomposedStringWithCanonicalMapping))
    r.record("ligature", sc("\u{FB00}".decomposedStringWithCanonicalMapping))
}
