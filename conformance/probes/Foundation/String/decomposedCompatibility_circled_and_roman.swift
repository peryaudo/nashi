// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_decomposedCompatibility_circled_and_roman(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("circled", sc("\u{2460}".decomposedStringWithCompatibilityMapping))
    r.record("roman", sc("\u{2163}".decomposedStringWithCompatibilityMapping))
}
