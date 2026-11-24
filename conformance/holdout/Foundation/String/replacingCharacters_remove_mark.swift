// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_remove_mark(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let text = "xu\u{308}y"
    let scalars = text.unicodeScalars
    let mark = scalars.index(scalars.startIndex, offsetBy: 2)
    r.record("value", sc(text.replacingCharacters(in: mark..<scalars.index(after: mark), with: "")))
}
