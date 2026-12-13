// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_locale_turkish_i_subrange(_ r: Recorder) {
    let base = "xx-I\u{131}i\u{130} I\u{307}--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: [(String, String.CompareOptions)] = [
        ("plain", [.regularExpression]),
        ("ci", [.regularExpression, .caseInsensitive]),
        ("anchoredCI", [.regularExpression, .anchored, .caseInsensitive]),
    ]
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("en_US", Locale(identifier: "en_US")),
        ("tr_TR", Locale(identifier: "tr_TR")),
        ("az_AZ", Locale(identifier: "az_AZ")),
    ]
    // name, pattern, range start, range end
    let cases: [(String, String, Int, Int)] = [
        ("smallI", "i", 3, 7),
        ("dotlessI", "\u{131}", 3, 7),
        ("capitalI", "I", 4, 7),
        ("capitalDotted", "\u{130}", 3, 7),
        ("dotlessAtCapital", "\u{131}", 3, 4),
        ("smallAtCapital", "i", 3, 4),
        ("dottedDecomposed", "\u{130}", 8, 10),
        ("smallDecomposed", "i", 8, 10),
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
