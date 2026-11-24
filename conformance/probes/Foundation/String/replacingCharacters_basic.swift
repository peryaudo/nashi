// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_basic(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "hello world"
    r.record("value", text.replacingCharacters(in: ix(text, 0)..<ix(text, 5), with: "howdy"))
}
