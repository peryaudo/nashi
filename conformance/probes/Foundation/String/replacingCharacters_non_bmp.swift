// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_non_bmp(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let text = "a\u{1F600}b"
    let start = text.index(after: text.startIndex)
    r.record("value", sc(text.replacingCharacters(in: start..<text.index(after: start), with: "\u{1F601}\u{1F601}")))
}
