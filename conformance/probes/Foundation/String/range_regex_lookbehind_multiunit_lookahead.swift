// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_multiunit_lookahead(_ r: Recorder) {
    // UTF-16: - 2, e 3, U+0301 4, U+0323 5, b 6, - 7.
    let base = "zz-e\u{301}\u{323}b--"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let slices: [(String, Substring)] = [
        ("holdsPrefix", base.dropFirst(2)),
        ("lacksHyphen", base.dropFirst(3)),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    // Lower bounds are inside the grapheme at 3; every lookahead reads at or past the upper bound.
    let cases: [(String, Int, Int, String)] = [
        ("two ahead", 4, 5, "(?<=-E).(?=\u{323}b)"),
        ("two notAhead", 4, 5, "(?<=-E).(?!\u{323}b)"),
        ("two variable ahead", 4, 5, "(?<=z?-E).(?=\u{323}b)"),
        ("two variable notAhead", 4, 5, "(?<=z?-E).(?!\u{323}b)"),
        ("three ahead", 5, 6, "(?<=-E\u{301}).(?=b-)"),
        ("three notAhead", 5, 6, "(?<=-E\u{301}).(?!b-)"),
        ("three variable ahead", 5, 6, "(?<=z?-E\u{301}).(?=b-)"),
        ("three variable notAhead", 5, 6, "(?<=z?-E\u{301}).(?!b-)"),
    ]
    let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    for (localeName, locale) in locales {
        for (sliceName, slice) in slices {
            for (name, lower, upper, pattern) in cases {
                let found = slice.range(
                    of: pattern, options: options, range: at(lower)..<at(upper), locale: locale)
                r.record("\(localeName) \(sliceName) \(name)", off(found))
            }
        }
    }
}
