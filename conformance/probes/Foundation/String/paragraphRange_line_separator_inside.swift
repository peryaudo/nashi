// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_paragraphRange_line_separator_inside(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "a\u{2028}b\nc"
    r.record("paragraph", off(text.paragraphRange(for: ix(text, 2)..<ix(text, 3)), text))
    r.record("line", off(text.lineRange(for: ix(text, 2)..<ix(text, 3)), text))
}
