// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_end_anchor_other(_ r: Recorder) {
    // UTF-16: k 4, e 5, U+0308 6, U+0323 7, + 8.
    let base = "ww::ke\u{308}\u{323}+m"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let slice = base[at(3)...]
    let ends: [(String, Int)] = [("beforeMarks", 6), ("betweenMarks", 7), ("afterMarks", 8), ("pastPlus", 9)]
    let locales: [(String, Locale?)] = [("nil", nil), ("de_DE", Locale(identifier: "de_DE"))]
    let patterns: [(String, String)] = [
        ("end", "(?<=J?K)E$"),
        ("dotEnd", "(?<=J?K).$"),
        ("ahead", "(?<=J?K)E(?=\\u0308)"),
        ("notAhead", "(?<=J?K)E(?!\\u0308)"),
        ("aheadEnd", "(?<=J?K)E(?=\\u0308)$"),
        ("notAheadEnd", "(?<=J?K)E(?!\\u0308)$"),
        ("aheadPlus", "(?<=J?K)E\\u0308\\u0323(?=\\+)"),
        ("notAheadPlus", "(?<=J?K)E\\u0308\\u0323(?!\\+)"),
    ]
    for (localeName, locale) in locales {
        for (endName, end) in ends {
            for (name, pattern) in patterns {
                let found = slice.range(
                    of: pattern, options: [.regularExpression, .anchored, .caseInsensitive],
                    range: at(4)..<at(end), locale: locale)
                r.record("\(localeName) \(endName) \(name)", off(found))
            }
        }
    }
}
