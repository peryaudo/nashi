// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_explicit_locale_inside_grapheme_word_boundary(_ r: Recorder) {
    // UTF-16: a 3, U+0323 4, U+0302 5, space 6, e 7, U+0301 8, t 9, - 10, é 11, t 12, - 13.
    let base = "zz-a\u{323}\u{302} e\u{301}t-\u{E9}t-"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("en_US", Locale(identifier: "en_US")),
        ("tr_TR", Locale(identifier: "tr_TR")),
    ]
    // Offsets 4 and 5 are inside the grapheme that begins at 3.
    let lowers: [(String, Int)] = [("fromBase", 3), ("fromFirstMark", 4), ("fromSecondMark", 5)]
    // name, pattern
    let patterns: [(String, String)] = [
        ("boundaryThenPrecomposed", "\\b\u{C9}T"),
        ("precomposedThenBoundary", "\u{C9}T\\b"),
        ("boundaryThenDecomposed", "\\bE\u{301}T"),
        ("decomposedThenBoundary", "E\u{301}T\\b"),
        ("nonBoundaryThenPrecomposed", "\\B\u{C9}T"),
        ("boundaryThenReorderedMarks", "\\b\u{302}\u{323}"),
        ("reorderedMarksThenBoundary", "\u{302}\u{323}\\b"),
        ("boundaryThenStoredMarks", "\\b\u{323}\u{302}"),
        ("storedMarksThenBoundary", "\u{323}\u{302}\\b"),
    ]
    for (localeName, locale) in locales {
        for (rangeName, lower) in lowers {
            for (name, pattern) in patterns {
                let found = slice.range(
                    of: pattern, options: [.regularExpression, .caseInsensitive],
                    range: at(lower)..<at(14), locale: locale)
                r.record("\(localeName) \(rangeName) \(name)", off(found))
            }
        }
    }
}
