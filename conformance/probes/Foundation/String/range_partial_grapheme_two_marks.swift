// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_partial_grapheme_two_marks(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "co\u{301}mo e\u{323}l"
    r.record("base", off(text.range(of: "o"), text))
    r.record("baseLiteral", off(text.range(of: "o", options: .literal), text))
    r.record("baseBelow", off(text.range(of: "e"), text))
    r.record("canonicalForm", off(text.range(of: "\u{F3}"), text))
    r.record("canonicalFormBackwards", off(text.range(of: "\u{F3}", options: .backwards), text))
}
