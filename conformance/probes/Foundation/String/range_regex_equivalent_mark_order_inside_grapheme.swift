// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_equivalent_mark_order_inside_grapheme(_ r: Recorder) {
    func search(_ base: String, _ pattern: String) -> [Int]? {
        // The range starts on the first mark, inside the grapheme that begins at 3.
        let slice = base.dropFirst(2)
        let lower = base.utf16.index(base.startIndex, offsetBy: 4)
        let upper = base.utf16.index(base.startIndex, offsetBy: 7)
        let options: String.CompareOptions = [.regularExpression, .caseInsensitive]
        guard let found = slice.range(of: pattern, options: options, range: lower..<upper, locale: nil) else {
            return nil
        }
        return [found.lowerBound.utf16Offset(in: base), found.upperBound.utf16Offset(in: base)]
    }
    // Each pair of spellings is one Swift string value. The first pair is searched in the
    // text's order first, the second pair in the reversed order first, so each order has
    // one search before its equivalent was seen and one after. No other probe uses these marks.
    let caron = "zz-e\u{30C}\u{323}x--"
    r.record("caron textOrderFirst", search(caron, "\u{30C}\u{323}"))
    r.record("caron reversedSecond", search(caron, "\u{323}\u{30C}"))
    let ring = "zz-e\u{30A}\u{323}x--"
    r.record("ring reversedFirst", search(ring, "\u{323}\u{30A}"))
    r.record("ring textOrderSecond", search(ring, "\u{30A}\u{323}"))
}
