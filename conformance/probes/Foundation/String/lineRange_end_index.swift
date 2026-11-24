// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lineRange_end_index(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let withNewline = "ab\n"
    let without = "ab"
    r.record("afterTrailingNewline", off(withNewline.lineRange(for: withNewline.endIndex..<withNewline.endIndex), withNewline))
    r.record("atEndOfLastLine", off(without.lineRange(for: without.endIndex..<without.endIndex), without))
}
