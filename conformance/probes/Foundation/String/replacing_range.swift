// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_range(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "aXbXcXd"
    r.record("value", text.replacingOccurrences(of: "X", with: "-", range: ix(text, 2)..<ix(text, 6)))
}
