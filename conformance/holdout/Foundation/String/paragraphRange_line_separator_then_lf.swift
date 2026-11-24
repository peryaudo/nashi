// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_paragraphRange_line_separator_then_lf(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "x\u{2028}y\u{2028}z\nw"
    r.record("paragraph", off(text.paragraphRange(for: ix(text, 4)..<ix(text, 4)), text))
    r.record("line", off(text.lineRange(for: ix(text, 4)..<ix(text, 4)), text))
}
