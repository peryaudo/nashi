// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_locale_turkish_i_word_other(_ r: Recorder) {
    let base = "q: DIYARBAKIR \u{130}zmir."
    let slice = base.dropFirst(1)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: [(String, String.CompareOptions)] = [
        ("ci", [.regularExpression, .caseInsensitive]),
        ("anchoredCI", [.regularExpression, .anchored, .caseInsensitive]),
    ]
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("tr_TR", Locale(identifier: "tr_TR")),
        ("az", Locale(identifier: "az")),
    ]
    // name, pattern, range start, range end
    let cases: [(String, String, Int, Int)] = [
        ("dotlessPrefix", "d\u{131}y", 3, 19),
        ("dottedPrefix", "diy", 3, 19),
        ("dotlessSuffix", "k\u{131}r", 3, 19),
        ("dottedTitle", "\u{130}ZM", 14, 19),
        ("smallTitle", "izm", 14, 19),
        ("capitalInLast", "IR", 11, 19),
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
