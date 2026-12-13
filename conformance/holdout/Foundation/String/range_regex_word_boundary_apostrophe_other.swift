// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_word_boundary_apostrophe_other(_ r: Recorder) {
    let base = "q isn't o'Ne\u{301}al we\u{2019}ll."
    let slice = base.dropFirst(1)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: [(String, String.CompareOptions)] = [
        ("ci", [.regularExpression, .caseInsensitive]),
    ]
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("en_GB", Locale(identifier: "en_GB")),
    ]
    // name, pattern, range start, range end
    let cases: [(String, String, Int, Int)] = [
        ("beforeApostrophe", "isn\\b", 2, 22),
        ("afterApostrophe", "\\bt\\b", 2, 22),
        ("nameTail", "\\bn\u{E9}al\\b", 8, 22),
        ("beforeCurly", "we\\b", 16, 22),
        ("firstNameWord", "\\b\\w+\\b", 8, 22),
        ("firstCurlyWord", "\\b\\w+\\b", 16, 22),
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
