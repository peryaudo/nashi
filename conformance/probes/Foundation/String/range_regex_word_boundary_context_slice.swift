// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_word_boundary_context_slice(_ r: Recorder) {
    // UTF-16: a 3, b 4, c 5, d 6. The range covers only bc.
    let base = "qq-abcd-zz"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // Both neighbors of bc are inside the first slice and outside the second.
    let slices: [(String, Substring)] = [("sliceHoldsContext", base[at(2)..<at(8)]), ("sliceEqualsRange", base[at(4)..<at(6)])]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    let patterns: [(String, String)] = [
        ("boundaryBefore", "\\bBC"), ("noBoundaryBefore", "\\BBC"),
        ("boundaryAfter", "BC\\b"), ("noBoundaryAfter", "BC\\B"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("unanchored", [.regularExpression, .caseInsensitive]),
        ("anchored", [.regularExpression, .caseInsensitive, .anchored]),
    ]
    for (localeName, locale) in locales {
        for (sliceName, slice) in slices {
            for (optionName, option) in options {
                for (name, pattern) in patterns {
                    let found = slice.range(of: pattern, options: option, range: at(4)..<at(6), locale: locale)
                    r.record("\(localeName) \(sliceName) \(optionName) \(name)", off(found))
                }
            }
        }
    }
}
