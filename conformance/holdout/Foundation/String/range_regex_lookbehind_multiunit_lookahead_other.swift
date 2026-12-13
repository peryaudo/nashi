// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_multiunit_lookahead_other(_ r: Recorder) {
    // UTF-16: . 3, a 4, U+0308 5, U+0302 6, K 7, ! 8.
    let base = "mmm.a\u{308}\u{302}K!??"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let slices: [(String, Substring)] = [
        ("holds", base.dropFirst(3)),
        ("lacks", base.dropFirst(4)),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("tr_TR", Locale(identifier: "tr_TR"))]
    let cases: [(String, Int, Int, String)] = [
        ("two ahead", 5, 6, "(?<=\\.A).(?=\u{302}K)"),
        ("two notAhead", 5, 6, "(?<=\\.A).(?!\u{302}K)"),
        ("two variable ahead", 5, 6, "(?<=m?\\.A).(?=\u{302}K)"),
        ("two variable notAhead", 5, 6, "(?<=m?\\.A).(?!\u{302}K)"),
        ("three ahead", 6, 7, "(?<=\\.A\u{308}).(?=K!)"),
        ("three notAhead", 6, 7, "(?<=\\.A\u{308}).(?!K!)"),
        ("three variable ahead", 6, 7, "(?<=m?\\.A\u{308}).(?=K!)"),
        ("three variable notAhead", 6, 7, "(?<=m?\\.A\u{308}).(?!K!)"),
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
