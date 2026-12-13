// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_unanchored(_ r: Recorder) {
    // UTF-16: q 3, x 4, a 5, y 6, x 7, a 8.
    let base = "zz-qxayxa--"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // The search starts at the first a: its context is outside the range, the second a's is inside.
    let slices: [(String, Substring)] = [
        ("sliceHoldsQX", base[at(2)...]),
        ("sliceHoldsX", base[at(4)...]),
        ("sliceStartsAtA", base[at(5)...]),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("ci", [.regularExpression, .caseInsensitive]),
        ("ciBackwards", [.regularExpression, .caseInsensitive, .backwards]),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    // name, pattern
    let patterns: [(String, String)] = [
        ("optional", "(?<=Q?X)A"),
        ("notOptional", "(?<!Q?X)A"),
        ("alternation", "(?<=QX|ZZZ)A"),
        ("notAlternation", "(?<!QX|ZZZ)A"),
        ("intersection", "(?<=X)[\\p{Block=Basic_Latin}&&\\p{L}]"),
        ("notIntersection", "(?<!X)[\\p{Block=Basic_Latin}&&a]"),
    ]
    for (localeName, locale) in locales {
        for (optionName, option) in options {
            for (sliceName, slice) in slices {
                for (name, pattern) in patterns {
                    let found = slice.range(of: pattern, options: option, range: at(5)..<at(9), locale: locale)
                    r.record("\(localeName) \(optionName) \(sliceName) \(name)", off(found))
                }
            }
        }
    }
}
