// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_paragraphRange_several_line_separators(_ r: Recorder) {
    let text = "p\u{2028}q\u{2028}r\u{2028}s\nt"
    func off(_ range: Range<String.Index>) -> [Int] {
        [range.lowerBound.utf16Offset(in: text), range.upperBound.utf16Offset(in: text)]
    }
    let at = String.Index(utf16Offset: 4, in: text)
    r.record("paragraph", off(text.paragraphRange(for: at..<at)))
    r.record("line", off(text.lineRange(for: at..<at)))
}
