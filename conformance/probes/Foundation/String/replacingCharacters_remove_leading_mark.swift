// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_remove_leading_mark(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let text = "pe\u{301}r"
    let scalars = text.unicodeScalars
    let mark = scalars.index(scalars.startIndex, offsetBy: 2)
    r.record("removed", sc(text.replacingCharacters(in: mark..<scalars.index(after: mark), with: "")))
    r.record("swapped", sc(text.replacingCharacters(in: mark..<scalars.index(after: mark), with: "\u{300}")))
}
