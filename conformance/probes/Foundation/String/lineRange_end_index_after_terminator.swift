// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lineRange_end_index_after_terminator(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let lf = "xyz\n"
    let cr = "xyz\r"
    let crlf = "p\r\nq\r\n"
    r.record("lf", off(lf.lineRange(for: lf.endIndex..<lf.endIndex), lf))
    r.record("cr", off(cr.lineRange(for: cr.endIndex..<cr.endIndex), cr))
    r.record("crlf", off(crlf.lineRange(for: crlf.endIndex..<crlf.endIndex), crlf))
    r.record("paragraphCrlf", off(crlf.paragraphRange(for: crlf.endIndex..<crlf.endIndex), crlf))
}
