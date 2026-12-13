// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_folding_slice_unanchored(_ r: Recorder) {
    let base = "zz--cafe\u{301} na\u{EF}ve \u{FF21}\u{FF22}\u{FF23} caf\u{E9} abc--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: [(String, String.CompareOptions)] = [
        ("ci", [.regularExpression, .caseInsensitive]),
        ("ciBoth", [.regularExpression, .caseInsensitive, .diacriticInsensitive, .widthInsensitive]),
        ("anchored", [.regularExpression, .anchored, .caseInsensitive]),
        ("anchoredBoth", [.regularExpression, .anchored, .caseInsensitive, .diacriticInsensitive, .widthInsensitive]),
    ]
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("en_US", Locale(identifier: "en_US")),
    ]
    // name, pattern, range start, range end
    let cases: [(String, String, Int, Int)] = [
        ("plainOnDecomposed", "CAFE", 4, 28),
        ("precomposedOnDecomposed", "CAF\u{C9}", 4, 28),
        ("decomposedOnPrecomposed", "cafe\u{301}", 9, 28),
        ("plainOnPrecomposed", "CAFE", 19, 28),
        ("plainOnDiaeresis", "NAIVE", 4, 28),
        ("asciiOnFullwidth", "abc", 4, 28),
        ("fullwidthOnAscii", "\u{FF41}\u{FF42}\u{FF43}", 19, 28),
        ("startsAtFullwidth", "abc", 16, 28),
        ("startsAtWord", "NAIVE", 10, 15),
        ("upperCutsGrapheme", "cafe", 4, 8),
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
