// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_range_tail(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "x.x.x.x"
    r.record("value", text.replacingOccurrences(of: "x", with: "yy", range: ix(text, 3)..<text.endIndex))
}
