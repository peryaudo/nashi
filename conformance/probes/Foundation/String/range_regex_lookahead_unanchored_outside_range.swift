// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookahead_unanchored_outside_range(_ r: Recorder) {
    // UTF-16: a 3, y 4, a 6, x 7. The range ends between the last a and x.
    let base = "qq-ay-ax-zz"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    // The x is inside the first slice and outside the second.
    let slices: [(String, Substring)] = [("sliceHoldsX", base[at(2)..<at(9)]), ("sliceEndsAtRange", base[at(2)..<at(7)])]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    let patterns: [(String, String)] = [("positive", "A(?=X)"), ("negative", "A(?!X)")]
    let directions: [(String, String.CompareOptions)] = [
        ("forward", [.regularExpression, .caseInsensitive]),
        ("backwards", [.regularExpression, .caseInsensitive, .backwards]),
    ]
    for (localeName, locale) in locales {
        for (sliceName, slice) in slices {
            for (direction, options) in directions {
                for (name, pattern) in patterns {
                    let found = slice.range(of: pattern, options: options, range: at(3)..<at(7), locale: locale)
                    r.record("\(localeName) \(sliceName) \(direction) \(name)", off(found))
                }
            }
        }
    }
}
