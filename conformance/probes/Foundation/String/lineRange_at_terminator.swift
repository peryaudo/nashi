// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lineRange_at_terminator(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "ab\ncd\nef"
    r.record("terminatorOnly", off(text.lineRange(for: ix(text, 2)..<ix(text, 3)), text))
    r.record("emptyBeforeTerminator", off(text.lineRange(for: ix(text, 2)..<ix(text, 2)), text))
}
