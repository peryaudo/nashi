// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_partial_grapheme(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "e\u{301}x"
    r.record("baseLetter", off(text.range(of: "e"), text))
    r.record("markOnly", off(text.range(of: "\u{301}"), text))
    r.record("literalBase", off(text.range(of: "e", options: .literal), text))
}
