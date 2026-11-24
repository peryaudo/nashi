// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCompatibility_halfwidth_kana_word(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("\u{FF8A}\u{FF9F}\u{FF9D}".precomposedStringWithCompatibilityMapping))
}
