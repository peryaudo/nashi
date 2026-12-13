// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_end_anchor_grapheme(_ r: Recorder) {
    // UTF-16: x 3, a 4, U+0301 5, - 6.
    let base = "qq-xa\u{301}-y"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // The slice holds the x before the range and everything after the range.
    let slice = base[at(2)...]
    let ends: [(String, Int)] = [("beforeMark", 5), ("afterMark", 6), ("pastDash", 7)]
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("en_US", Locale(identifier: "en_US")),
        ("tr_TR", Locale(identifier: "tr_TR")),
    ]
    // The variable-length lookbehind sends each pattern past Swift Regex to ICU.
    let patterns: [(String, String)] = [
        ("end", "(?<=Q?X)A$"),
        ("dotEnd", "(?<=Q?X).$"),
        ("ahead", "(?<=Q?X)A(?=\\u0301)"),
        ("notAhead", "(?<=Q?X)A(?!\\u0301)"),
        ("aheadEnd", "(?<=Q?X)A(?=\\u0301)$"),
        ("notAheadEnd", "(?<=Q?X)A(?!\\u0301)$"),
        ("aheadDash", "(?<=Q?X)A\\u0301(?=-)"),
        ("notAheadDash", "(?<=Q?X)A\\u0301(?!-)"),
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
