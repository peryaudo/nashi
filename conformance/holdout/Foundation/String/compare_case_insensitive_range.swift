// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_case_insensitive_range(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "--WORD--"
    r.record("value", text.compare("word", options: .caseInsensitive, range: ix(text, 2)..<ix(text, 6)).rawValue)
}
