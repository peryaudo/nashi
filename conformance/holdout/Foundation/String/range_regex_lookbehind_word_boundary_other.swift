// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_word_boundary_other(_ r: Recorder) {
    // UTF-16: m 4, n 5, o 6, p 7, k 8.
    let base = "ww++mnopk::"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let slices: [(String, Substring)] = [("sliceHoldsMN", base[at(3)...]), ("sliceEqualsRange", base[at(6)..<at(8)])]
    let locales: [(String, Locale?)] = [("nil", nil), ("de_DE", Locale(identifier: "de_DE"))]
    let patterns: [(String, String)] = [
        ("behind", "(?<=MN|QQQ)OP"),
        ("behindBoundary", "(?<=MN|QQQ)\\bOP"),
        ("behindNoBoundary", "(?<=MN|QQQ)\\BOP"),
        ("notBehindBoundary", "(?<!MN|QQQ)\\bOP"),
        ("notBehindNoBoundary", "(?<!MN|QQQ)\\BOP"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("forward", [.regularExpression, .caseInsensitive]),
        ("anchored", [.regularExpression, .caseInsensitive, .anchored]),
    ]
    for (localeName, locale) in locales {
        for (sliceName, slice) in slices {
            for (optionName, option) in options {
                for (name, pattern) in patterns {
                    let found = slice.range(of: pattern, options: option, range: at(6)..<at(8), locale: locale)
                    r.record("\(localeName) \(sliceName) \(optionName) \(name)", off(found))
                }
            }
        }
    }
}
