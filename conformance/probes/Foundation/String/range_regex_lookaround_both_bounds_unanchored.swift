// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookaround_both_bounds_unanchored(_ r: Recorder) {
    // UTF-16: x 3, a 4, y 5, x 6, a 7, y 8, x 9, a 10, y 11.
    let base = "zz-xayxayxay--"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // The range leaves out the first x and the last y. Only the first slice still holds them.
    let slices: [(String, Substring)] = [
        ("sliceHoldsContext", base[at(2)...]),
        ("sliceIsRange", base[at(4)..<at(11)]),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("forward", [.regularExpression, .caseInsensitive]),
        ("backwards", [.regularExpression, .caseInsensitive, .backwards]),
    ]
    // A variable-length lookbehind, and a set intersection after a fixed one.
    let latin = "[\\p{Block=Basic_Latin}&&a]"
    // name, pattern
    let patterns: [(String, String)] = [
        ("variable behindAhead", "(?<=Q?X)A(?=Y)"),
        ("variable behindNotAhead", "(?<=Q?X)A(?!Y)"),
        ("variable notBehindAhead", "(?<!Q?X)A(?=Y)"),
        ("variable notBehindNotAhead", "(?<!Q?X)A(?!Y)"),
        ("intersection behindAhead", "(?<=X)" + latin + "(?=Y)"),
        ("intersection behindNotAhead", "(?<=X)" + latin + "(?!Y)"),
        ("intersection notBehindAhead", "(?<!X)" + latin + "(?=Y)"),
        ("intersection notBehindNotAhead", "(?<!X)" + latin + "(?!Y)"),
    ]
    for (sliceName, slice) in slices {
        for (optionName, option) in options {
            for (name, pattern) in patterns {
                let found = slice.range(of: pattern, options: option, range: at(4)..<at(11), locale: nil)
                r.record("\(sliceName) \(optionName) \(name)", off(found))
            }
        }
    }
}
