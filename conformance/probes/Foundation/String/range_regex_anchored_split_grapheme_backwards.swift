// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_anchored_split_grapheme_backwards(_ r: Recorder) {
    // UTF-16: e 3, U+0301 4, U+0323 5, I 6, b 7, U+0308 8, U+0323 9.
    let base = "zz-e\u{301}\u{323}Ib\u{308}\u{323}--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let plain: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    let options: [(String, String.CompareOptions)] = [
        ("anchoredCI", plain),
        ("foldingBackwards", plain.union([.diacriticInsensitive, .widthInsensitive, .backwards])),
    ]
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("en_US", Locale(identifier: "en_US")),
        ("tr_TR", Locale(identifier: "tr_TR")),
    ]
    // name, pattern
    let patterns: [(String, String)] = [
        ("dot", "."),
        ("firstMark", "\u{301}"),
        ("marksAndSmallI", "\u{301}\u{323}i"),
        ("marksAndFullwidthI", "\u{301}\u{323}\u{FF49}"),
        ("letterAfterMarks", "i"),
        ("lastBase", "b"),
        ("lastBaseAndMark", "b\u{308}"),
    ]
    // Both ranges start on a combining mark and end between the marks of the last grapheme.
    let ranges: [(String, Int, Int)] = [("fromFirstMark", 4, 9), ("fromSecondMark", 5, 9)]
    for (localeName, locale) in locales {
        for (optionName, option) in options {
            for (rangeName, lower, upper) in ranges {
                for (name, pattern) in patterns {
                    let found = slice.range(of: pattern, options: option, range: at(lower)..<at(upper), locale: locale)
                    r.record("\(localeName) \(optionName) \(rangeName) \(name)", off(found))
                }
            }
        }
    }
}
