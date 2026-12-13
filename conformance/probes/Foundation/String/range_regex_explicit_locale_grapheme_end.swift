// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_explicit_locale_grapheme_end(_ r: Recorder) {
    // UTF-16: a 4, U+0308 5, U+0323 6, - 7, I 8, U+0307 9, - 10.
    let base = "ww: a\u{308}\u{323}-I\u{307}-"
    let slice = base.dropFirst(3)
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
    // Each range starts on a base letter and ends inside its grapheme or just after it.
    let ranges: [(String, Int, Int)] = [
        ("aBeforeMarks", 4, 5),
        ("aBetweenMarks", 4, 6),
        ("aAfterGrapheme", 4, 7),
        ("aOneFurther", 4, 8),
        ("iBeforeMark", 8, 9),
        ("iAfterGrapheme", 8, 10),
        ("iOneFurther", 8, 11),
    ]
    // name, pattern
    let patterns: [(String, String)] = [
        ("dot", "."),
        ("letterClass", "[a-z]"),
        ("negatedClass", "[^x]"),
        ("accentClass", "[\u{E4}\u{130}]"),
        ("wordClass", "\\w"),
    ]
    for (localeName, locale) in locales {
        for (rangeName, lower, upper) in ranges {
            for (name, pattern) in patterns {
                let found = slice.range(
                    of: pattern, options: [.regularExpression, .anchored, .caseInsensitive],
                    range: at(lower)..<at(upper), locale: locale)
                r.record("\(localeName) \(rangeName) \(name)", off(found))
            }
        }
    }
}
