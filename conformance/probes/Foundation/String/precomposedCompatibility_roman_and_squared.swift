// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCompatibility_roman_and_squared(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("roman", sc("\u{2163}".precomposedStringWithCompatibilityMapping))
    r.record("squared", sc("\u{3392}".precomposedStringWithCompatibilityMapping))
}
