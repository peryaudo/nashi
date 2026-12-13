// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_unanchored_other(_ r: Recorder) {
    // UTF-16: m 4, n 5, b 6, k 7, n 8, b 9.
    let base = "ww--mnbknb++"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let slices: [(String, Substring)] = [
        ("sliceHoldsMN", base[at(3)...]),
        ("sliceHoldsN", base[at(5)...]),
        ("sliceStartsAtB", base[at(6)...]),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("ci", [.regularExpression, .caseInsensitive]),
        ("ciBackwards", [.regularExpression, .caseInsensitive, .backwards]),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    // name, pattern
    let patterns: [(String, String)] = [
        ("optional", "(?<=M?N)B"),
        ("notOptional", "(?<!M?N)B"),
        ("alternation", "(?<=MN|QQQ)B"),
        ("notAlternation", "(?<!MN|QQQ)B"),
        ("intersection", "(?<=N)[\\p{Word_Break=ALetter}&&\\p{L}]"),
        ("notIntersection", "(?<!N)[\\p{Word_Break=ALetter}&&b]"),
    ]
    for (localeName, locale) in locales {
        for (optionName, option) in options {
            for (sliceName, slice) in slices {
                for (name, pattern) in patterns {
                    let found = slice.range(of: pattern, options: option, range: at(6)..<at(10), locale: locale)
                    r.record("\(localeName) \(optionName) \(sliceName) \(name)", off(found))
                }
            }
        }
    }
}
