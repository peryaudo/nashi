// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_anchored_width_substring(_ r: Recorder) {
    let base = "zz--\u{FF21}\u{FF22}\u{FF23} abc--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let plain: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    let options: [(String, String.CompareOptions)] = [
        ("without", plain),
        ("width", plain.union(.widthInsensitive)),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    // name, pattern, range start, range end
    let cases: [(String, String, Int, Int)] = [
        ("asciiPatternFullwidth", "abc", 4, 7),
        ("fullwidthPatternAscii", "\u{FF41}\u{FF42}\u{FF43}", 8, 11),
        ("sameFullwidth", "\u{FF41}\u{FF42}\u{FF43}", 4, 7),
        ("sameAscii", "ABC", 8, 11),
        ("startBeforeMatch", "ABC", 7, 11),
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
