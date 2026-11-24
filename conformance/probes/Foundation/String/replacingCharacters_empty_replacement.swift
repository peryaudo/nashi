// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_empty_replacement(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "abcd"
    r.record("value", text.replacingCharacters(in: ix(text, 1)..<ix(text, 3), with: ""))
}
