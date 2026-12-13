// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_word_boundary_apostrophe_slice(_ r: Recorder) {
    let base = "zz can't cafe\u{301}'s l\u{2019}e\u{301}te\u{301} dogs' --"
    let slice = base.dropFirst(2)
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
        ("en_US", Locale(identifier: "en_US")),
    ]
    // name, pattern, range start, range end
    let cases: [(String, String, Int, Int)] = [
        ("beforeApostrophe", "can\\b", 3, 31),
        ("afterApostrophe", "\\bt\\b", 3, 31),
        ("decomposedBeforeApostrophe", "caf\u{E9}\\b", 9, 31),
        ("decomposedAfterApostrophe", "\\bs\\b", 9, 31),
        ("beforeCurly", "\\bl\\b", 17, 31),
        ("afterCurly", "\\b\u{E9}t\u{E9}\\b", 17, 31),
        ("trailingApostrophe", "dogs\\b", 25, 31),
        ("firstWord", "\\b\\w+\\b", 3, 31),
        ("firstDecomposedWord", "\\b\\w+\\b", 9, 31),
        ("firstCurlyWord", "\\b\\w+\\b", 17, 31),
        ("rangeEndsBeforeApostrophe", "can\\b", 3, 6),
        ("rangeStartsAfterApostrophe", "\\bt", 7, 31),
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
