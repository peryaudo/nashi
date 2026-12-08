// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_remove_trailing_mark(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let text = "ab\u{323}"
    let scalars = text.unicodeScalars
    let mark = scalars.index(scalars.startIndex, offsetBy: 2)
    r.record("removeMark", sc(text.replacingCharacters(in: mark..<scalars.endIndex, with: "")))
    let other = "n\u{303}o"
    let os = other.unicodeScalars
    r.record("removeBase", sc(other.replacingCharacters(in: os.startIndex..<os.index(after: os.startIndex), with: "")))
}
