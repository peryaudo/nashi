// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_explicit_locale_inside_grapheme_word_boundary_other(_ r: Recorder) {
    // UTF-16: o 2, U+0308 3, U+0301 4, space 5, a 6, U+030A 7, n 8, space 9, å 10, n 11, . 12.
    let base = "q:o\u{308}\u{301} a\u{30A}n \u{E5}n."
    let slice = base.dropFirst(1)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let locale = Locale(identifier: "de_DE")
    let lowers: [(String, Int)] = [("fromFirstMark", 3), ("fromSecondMark", 4)]
    // name, pattern
    let patterns: [(String, String)] = [
        ("boundaryThenPrecomposed", "\\b\u{C5}N"),
        ("decomposedThenBoundary", "A\u{30A}N\\b"),
        ("composedMarkThenBoundary", "\u{344}\\b"),
        ("boundaryThenComposedMark", "\\b\u{344}"),
        ("storedMarksThenBoundary", "\u{308}\u{301}\\b"),
    ]
    for (rangeName, lower) in lowers {
        for (name, pattern) in patterns {
            let found = slice.range(
                of: pattern, options: [.regularExpression, .caseInsensitive],
                range: at(lower)..<at(13), locale: locale)
            r.record("\(rangeName) \(name)", off(found))
        }
    }
}
