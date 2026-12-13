// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lineRange_paragraph_separator_then_lf(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "ab\u{2029}cd\u{2028}ef\ngh\u{2029}"
    for (name, n) in [("inCd", 4), ("inEf", 8), ("inGh", 11), ("atEnd", 12)] {
        let i = ix(text, n)
        r.record("line_" + name, off(text.lineRange(for: i..<i), text))
        r.record("paragraph_" + name, off(text.paragraphRange(for: i..<i), text))
    }
}
