// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_decomposedCanonical_hangul_lv_trailing(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("acThenKiyeok", sc("\u{AC00}\u{11A8}".decomposedStringWithCanonicalMapping))
    r.record("ac", sc("\u{AC00}".decomposedStringWithCanonicalMapping))
}
