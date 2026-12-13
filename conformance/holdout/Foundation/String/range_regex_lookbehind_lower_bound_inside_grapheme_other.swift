// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_lower_bound_inside_grapheme_other(_ r: Recorder) {
    // UTF-16: a 4, U+0308 5, U+0302 6, K 7, ! 8.
    let base = "mmm.a\u{308}\u{302}K!??"
    let slice = base.dropFirst(3)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let locales: [(String, Locale?)] = [("nil", nil), ("tr_TR", Locale(identifier: "tr_TR"))]
    let cases: [(String, Int, String)] = [
        ("first positive", 5, "(?<=A)."),
        ("first negative", 5, "(?<!A)."),
        ("second positive", 6, "(?<=\u{308})."),
        ("second negative", 6, "(?<!\u{308})."),
    ]
    for (localeName, locale) in locales {
        for (name, lower, pattern) in cases {
            let found = slice.range(
                of: pattern, options: [.regularExpression, .anchored, .caseInsensitive],
                range: at(lower)..<at(8), locale: locale)
            r.record("\(localeName) \(name)", off(found))
        }
    }
}
