// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_icu_only_anchored_backwards_split_grapheme(_ r: Recorder) {
    // UTF-16: e 3, U+0301 4, U+0323 5, x 6, y 7, - 8.
    let base = "zz-e\u{301}\u{323}xy--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let forward: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    let options: [(String, String.CompareOptions)] = [
        ("anchored", forward),
        ("anchoredBackwards", forward.union(.backwards)),
    ]
    // Every pattern has a set intersection with a Block property.
    // name, pattern
    let patterns: [(String, String)] = [
        ("marksAtStart", "[\\p{M}&&\\p{Block=Combining_Diacritical_Marks}]+"),
        ("lastLetterAtEnd", "[Y&&\\p{Block=Basic_Latin}]"),
        ("baseBeforeBound", "[E&&\\p{Block=Basic_Latin}]"),
        ("letterAfterGrapheme", "[X&&\\p{Block=Basic_Latin}]"),
        ("lettersToEnd", "[\\p{L}&&\\p{Block=Basic_Latin}]+"),
        ("markAfterLookbehind", "(?<=q?e)[\\p{M}&&\\p{Block=Combining_Diacritical_Marks}]"),
    ]
    // Both ranges start on a combining mark, inside the grapheme that begins at 3.
    let ranges: [(String, Int, Int)] = [("fromFirstMark", 4, 8), ("fromSecondMark", 5, 8)]
    for (optionName, option) in options {
        for (rangeName, lower, upper) in ranges {
            for (name, pattern) in patterns {
                let found = slice.range(of: pattern, options: option, range: at(lower)..<at(upper), locale: nil)
                r.record("\(optionName) \(rangeName) \(name)", off(found))
            }
        }
    }
}
