// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookahead_outside_range(_ r: Recorder) {
    // UTF-16: A 3, y 4.
    let base = "qq-Ay-zz"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // The following y is inside the first slice and outside the second.
    let slices: [(String, Substring)] = [("sliceHoldsY", base[at(2)..<at(6)]), ("sliceEndsAtA", base[at(2)..<at(4)])]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    let patterns: [(String, String)] = [("positive", "a(?=y)"), ("negative", "a(?!y)")]
    for (localeName, locale) in locales {
        for (sliceName, slice) in slices {
            for (name, pattern) in patterns {
                let found = slice.range(
                    of: pattern, options: [.regularExpression, .anchored, .caseInsensitive],
                    range: at(3)..<at(4), locale: locale)
                r.record("\(localeName) \(sliceName) \(name)", off(found))
            }
        }
    }
}
