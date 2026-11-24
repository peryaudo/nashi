// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_decomposedCompatibility_fullwidth(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("\u{FF21}\u{FF11}\u{FF76}".decomposedStringWithCompatibilityMapping))
}
