// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_scalar_index_mid_grapheme(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let text = "ae\u{301}c"
    let scalars = text.unicodeScalars
    let start = scalars.index(scalars.startIndex, offsetBy: 1)
    let end = scalars.index(start, offsetBy: 1)
    r.record("baseOnly", sc(text.replacingCharacters(in: start..<end, with: "E")))
    r.record("markOnly", sc(text.replacingCharacters(in: end..<scalars.index(after: end), with: "")))
}
