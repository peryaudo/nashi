// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_anchored_diacritic_substring(_ r: Recorder) {
    let base = "zz--caf\u{E9} cafe cafe\u{301}--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let plain: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    let options: [(String, String.CompareOptions)] = [
        ("without", plain),
        ("diacritic", plain.union(.diacriticInsensitive)),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    // name, pattern, range start, range end
    let cases: [(String, String, Int, Int)] = [
        ("plainPatternPrecomposed", "CAFE", 4, 8),
        ("plainPatternDecomposed", "CAFE", 14, 19),
        ("accentedPatternPlain", "CAF\u{C9}", 9, 13),
        ("sameAccent", "CAF\u{C9}", 4, 8),
        ("samePlain", "CAFE", 9, 13),
        ("startBeforeMatch", "CAFE", 8, 13),
    ]
    for (localeName, locale) in locales {
        for (optionName, option) in options {
            for (name, pattern, lower, upper) in cases {
                let found = slice.range(of: pattern, options: option, range: at(lower)..<at(upper), locale: locale)
                r.record("\(localeName) \(optionName) \(name)", off(found))
            }
        }
    }
}
