// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_range(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "xxabcxx"
    r.record("value", text.compare("abc", range: ix(text, 2)..<ix(text, 5)).rawValue)
    r.record("shorterRange", text.compare("abc", range: ix(text, 2)..<ix(text, 4)).rawValue)
}
