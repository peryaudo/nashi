// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_variable_length(_ r: Recorder) {
    // UTF-16: q 3, x 4, a 5, y 6.
    let base = "zz-qxay--"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // The search range starts at a, so all preceding text is outside it.
    let slices: [(String, Substring)] = [
        ("sliceHoldsQX", base[at(2)...]),
        ("sliceHoldsX", base[at(4)...]),
        ("sliceStartsAtA", base[at(5)...]),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    // name, pattern
    let patterns: [(String, String)] = [
        ("optional", "(?<=Q?X)A"),
        ("notOptional", "(?<!Q?X)A"),
        ("alternation", "(?<=QX|ZZZ)A"),
        ("notAlternation", "(?<!QX|ZZZ)A"),
        ("unbounded", "(?<=X+)A"),
    ]
    let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    for (localeName, locale) in locales {
        for (sliceName, slice) in slices {
            for (name, pattern) in patterns {
                let found = slice.range(of: pattern, options: options, range: at(5)..<at(7), locale: locale)
                r.record("\(localeName) \(sliceName) \(name)", off(found))
            }
        }
    }
}
