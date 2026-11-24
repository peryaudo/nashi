// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_greek(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("\u{3B1}\u{3B2} \u{391}\u{392}".capitalized))
}
