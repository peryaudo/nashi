// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_equivalent_class_range_inside_grapheme(_ r: Recorder) {
    // UTF-16: x 3, U+0301 4, q 5, d 6. Every search starts at the mark, inside x's grapheme.
    let base = "zz-x\u{301}qd--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // The two patterns are equal as Swift strings. As scalars, the first is a class holding
    // b through e and U+0301, and the second a class holding b through U+00E9.
    // No other probe uses either, so the first search meets a process that has not seen them.
    let decomposed = "[b-e\u{301}]"
    let precomposed = "[b-\u{E9}]"
    let plain: String.CompareOptions = [.regularExpression, .caseInsensitive]
    let steps: [(String, String)] = [
        ("decomposedAlone", decomposed),
        ("precomposed", precomposed),
        ("decomposedAfter", decomposed),
    ]
    for (name, pattern) in steps {
        let found = slice.range(of: pattern, options: plain, range: at(4)..<at(7), locale: nil)
        r.record("\(name) unanchored", off(found))
        let prefix = slice.range(of: pattern, options: plain.union(.anchored), range: at(4)..<at(7), locale: nil)
        r.record("\(name) anchored", off(prefix))
    }
}
