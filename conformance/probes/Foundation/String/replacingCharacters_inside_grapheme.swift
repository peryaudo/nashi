// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_inside_grapheme(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let text = "ae\u{301}b"
    let scalars = text.unicodeScalars
    let base = scalars.index(after: scalars.startIndex)
    let mark = scalars.index(after: base)
    r.record("value", sc(text.replacingCharacters(in: base..<mark, with: "o")))
}
