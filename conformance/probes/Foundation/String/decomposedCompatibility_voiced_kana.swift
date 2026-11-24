// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_decomposedCompatibility_voiced_kana(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("halfwidth", sc("\u{FF76}\u{FF9E}".decomposedStringWithCompatibilityMapping))
    r.record("fullwidth", sc("\u{30AC}".decomposedStringWithCompatibilityMapping))
}
