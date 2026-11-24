// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lineRange_range_expressions(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "ab\ncd\nef"
    r.record("closed", off(text.lineRange(for: ix(text, 3)...ix(text, 4)), text))
    r.record("partialFrom", off(text.lineRange(for: ix(text, 4)...), text))
    r.record("partialUpTo", off(text.lineRange(for: ..<ix(text, 4)), text))
}
