// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_range_empty(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "abc"
    r.record("againstEmpty", text.compare("", range: ix(text, 1)..<ix(text, 1)).rawValue)
    r.record("againstLetter", text.compare("a", range: ix(text, 1)..<ix(text, 1)).rawValue)
}
