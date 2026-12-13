// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_anchored_folding_slice_other(_ r: Recorder) {
    let base = "qqq:\u{F6}l \u{FF17}\u{FF18} ol 78;"
    let slice = base.dropFirst(3)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let plain: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    let options: [(String, String.CompareOptions)] = [
        ("without", plain),
        ("diacritic", plain.union(.diacriticInsensitive)),
        ("width", plain.union(.widthInsensitive)),
        ("both", plain.union([.diacriticInsensitive, .widthInsensitive])),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("fr_FR", Locale(identifier: "fr_FR"))]
    // name, pattern, range start, range end
    let cases: [(String, String, Int, Int)] = [
        ("plainPatternAccented", "OL", 4, 6),
        ("accentedPatternPlain", "\u{D6}L", 10, 12),
        ("asciiDigitsFullwidth", "7[0-9]", 7, 9),
        ("fullwidthDigitsAscii", "\u{FF17}\u{FF18}", 13, 15),
        ("sameAccent", "\u{D6}L", 4, 6),
        ("startBeforeMatch", "OL", 9, 12),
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
