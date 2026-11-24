// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_range_boundary(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "abcabc"
    r.record("cutsMatch", text.replacingOccurrences(of: "abc", with: "#", range: ix(text, 0)..<ix(text, 5)))
    r.record("emptyRange", text.replacingOccurrences(of: "abc", with: "#", range: ix(text, 3)..<ix(text, 3)))
}
