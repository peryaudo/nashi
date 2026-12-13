// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_hangul_lv_trailing(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("acThenKiyeok", sc("\u{AC00}\u{11A8}".precomposedStringWithCanonicalMapping))
    r.record("acThenNieun", sc("\u{AC00}\u{11AB}".precomposedStringWithCanonicalMapping))
    r.record("acThenTwoTrailing", sc("\u{AC00}\u{11A8}\u{11A8}".precomposedStringWithCanonicalMapping))
}
