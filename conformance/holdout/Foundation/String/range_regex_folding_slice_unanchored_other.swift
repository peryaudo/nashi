// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_folding_slice_unanchored_other(_ r: Recorder) {
    let base = "qq: o\u{308}re \u{FF15}\u{FF16} \u{F6}re 56."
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
        ("fr_FR", Locale(identifier: "fr_FR")),
    ]
    // name, pattern, range start, range end
    let cases: [(String, String, Int, Int)] = [
        ("plainOnDecomposed", "ORE", 4, 19),
        ("precomposedOnDecomposed", "\u{D6}RE", 4, 19),
        ("decomposedOnPrecomposed", "o\u{308}re", 9, 19),
        ("asciiOnFullwidth", "56", 4, 19),
        ("fullwidthOnAscii", "\u{FF15}\u{FF16}", 11, 19),
        ("startsAtFullwidth", "5[0-9]", 9, 19),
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
