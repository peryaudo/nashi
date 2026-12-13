// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lineRange_inside_crlf_pair(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "aa\r\nbb\r\ncc"
    r.record("beforeLF", off(text.lineRange(for: ix(text, 3)..<ix(text, 3)), text))
    r.record("afterCRLF", off(text.lineRange(for: ix(text, 4)..<ix(text, 4)), text))
    r.record("secondCRLFmid", off(text.lineRange(for: ix(text, 7)..<ix(text, 7)), text))
    r.record("spanTwo", off(text.lineRange(for: ix(text, 1)..<ix(text, 5)), text))
}
