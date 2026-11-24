// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_empty_range(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "abcd"
    r.record("value", text.replacingCharacters(in: ix(text, 2)..<ix(text, 2), with: "--"))
}
