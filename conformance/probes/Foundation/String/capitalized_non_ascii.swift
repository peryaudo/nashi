// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_non_ascii(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("accent", sc("\u{E9}cole \u{C9}T\u{C9}".capitalized))
    r.record("sharpS", sc("\u{DF}a".capitalized))
    r.record("digraph", sc("\u{1C6}a \u{1C4}A".capitalized))
}
