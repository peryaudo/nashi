// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_lookbehind_split_grapheme(_ r: Recorder) {
    // UTF-16: x 3, e 4, U+0301 5, - 6.
    let base = "qq-xe\u{301}--"
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let slice = base[at(2)...]
    // The search starts at e, so the x the lookbehind needs is outside the range.
    let ends: [(String, Int)] = [("beforeMark", 5), ("afterMark", 6), ("pastDash", 7)]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    for (localeName, locale) in locales {
        for (endName, end) in ends {
            let found = slice.range(
                of: "(?<=x).", options: [.regularExpression, .anchored, .caseInsensitive],
                range: at(4)..<at(end), locale: locale)
            r.record("\(localeName) \(endName)", off(found))
        }
    }
}
