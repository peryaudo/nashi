// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_variable_length_other(_ r: Recorder) {
    // UTF-16: m 2, n 3, K 4, w 5.
    let base = "j.mnKw.."
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let slices: [(String, Substring)] = [
        ("whole", base[at(1)...]),
        ("partial", base[at(3)...]),
        ("none", base[at(4)...]),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("fr_FR", Locale(identifier: "fr_FR"))]
    let patterns: [(String, String)] = [
        ("counted", "(?<=[mn]{1,2})k"),
        ("notCounted", "(?<![mn]{1,2})k"),
        ("alternation", "(?<=mn|jjj)k"),
        ("notAlternation", "(?<!mn|jjj)k"),
        ("unbounded", "(?<=n*)k"),
    ]
    let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    for (localeName, locale) in locales {
        for (sliceName, slice) in slices {
            for (name, pattern) in patterns {
                let found = slice.range(of: pattern, options: options, range: at(4)..<at(6), locale: locale)
                r.record("\(localeName) \(sliceName) \(name)", off(found))
            }
        }
    }
}
