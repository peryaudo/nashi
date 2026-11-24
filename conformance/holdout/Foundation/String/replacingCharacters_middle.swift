// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_middle(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "2026-11-24"
    r.record("value", text.replacingCharacters(in: ix(text, 5)..<ix(text, 7), with: "Nov"))
}
