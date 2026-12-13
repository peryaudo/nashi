// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_outside_range(_ r: Recorder) {
    // UTF-16: x 3, A 4, y 5, a 6.
    let base = "qq-xAya--"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // The preceding x is inside the first slice and outside the second.
    let slices: [(String, Substring)] = [("sliceHoldsX", base[at(2)...]), ("sliceStartsAtA", base[at(4)...])]
    let options: [(String, String.CompareOptions)] = [
        ("ci", [.regularExpression, .caseInsensitive]),
        ("anchoredCI", [.regularExpression, .anchored, .caseInsensitive]),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    // name, pattern
    let patterns: [(String, String)] = [
        ("positive", "(?<=x)a"),
        ("negative", "(?<!x)a"),
    ]
    for (localeName, locale) in locales {
        for (optionName, option) in options {
            for (sliceName, slice) in slices {
                for (name, pattern) in patterns {
                    let found = slice.range(of: pattern, options: option, range: at(4)..<at(7), locale: locale)
                    r.record("\(localeName) \(optionName) \(sliceName) \(name)", off(found))
                }
            }
        }
    }
}
