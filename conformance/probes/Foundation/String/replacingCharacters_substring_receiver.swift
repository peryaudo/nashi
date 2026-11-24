// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_substring_receiver(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "0123456789"
    let slice = text[ix(text, 3)..<ix(text, 8)]
    r.record("value", slice.replacingCharacters(in: ix(text, 4)..<ix(text, 6), with: "_"))
}
