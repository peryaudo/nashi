// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lineRange_substring_receiver(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "ab\ncd\nef\ngh"
    let slice = text[ix(text, 4)..<ix(text, 10)]
    r.record("range", off(slice.lineRange(for: ix(text, 6)..<ix(text, 7)), text))
    r.record("firstPartialLine", off(slice.lineRange(for: ix(text, 4)..<ix(text, 4)), text))
}
