// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lineRange_first_line(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "first\nsecond"
    r.record("range", off(text.lineRange(for: ix(text, 2)..<ix(text, 2)), text))
}
