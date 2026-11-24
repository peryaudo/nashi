// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_partial_grapheme_umlaut(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "ba\u{308}r"
    r.record("baseLetter", off(text.range(of: "a"), text))
    r.record("literalBase", off(text.range(of: "a", options: .literal), text))
}
