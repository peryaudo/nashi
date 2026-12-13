// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_lower_bound_inside_grapheme(_ r: Recorder) {
    // UTF-16: e 3, U+0301 4, U+0323 5, b 6, - 7.
    let base = "zz-e\u{301}\u{323}b--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    // The unit each lookbehind asks about lies before the search range.
    let cases: [(String, Int, String)] = [
        ("fromFirstMark afterBase", 4, "(?<=e)."),
        ("fromFirstMark notAfterBase", 4, "(?<!e)."),
        ("fromSecondMark afterFirstMark", 5, "(?<=\u{301})."),
        ("fromSecondMark notAfterFirstMark", 5, "(?<!\u{301})."),
    ]
    for (localeName, locale) in locales {
        for (name, lower, pattern) in cases {
            let found = slice.range(
                of: pattern, options: [.regularExpression, .anchored, .caseInsensitive],
                range: at(lower)..<at(7), locale: locale)
            r.record("\(localeName) \(name)", off(found))
        }
    }
}
