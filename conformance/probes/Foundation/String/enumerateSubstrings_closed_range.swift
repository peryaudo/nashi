// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_closed_range(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "ab\ncd\nef"
    var seen: [String] = []
    text.enumerateSubstrings(in: ix(text, 0)...ix(text, 3), options: .byLines) { substring, _, _, _ in
        seen.append(substring ?? "<nil>")
    }
    r.record("seen", seen)
}
