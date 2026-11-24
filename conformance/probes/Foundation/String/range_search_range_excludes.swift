// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_search_range_excludes(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "abcabc"
    r.record("cutMatch", off(text.range(of: "abc", range: ix(text, 1)..<ix(text, 5)), text))
    r.record("emptyRange", off(text.range(of: "a", range: ix(text, 3)..<ix(text, 3)), text))
}
