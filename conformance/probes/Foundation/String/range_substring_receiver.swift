// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_substring_receiver(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "abc-abc-abc"
    let slice = text[ix(text, 2)..<ix(text, 9)]
    let found = slice.range(of: "abc")
    r.record("range", off(found, text))
    r.record("backwards", off(slice.range(of: "abc", options: .backwards), text))
}
