// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_anchored_split_grapheme_backwards_other(_ r: Recorder) {
    // UTF-16: o 4, U+0302 5, U+0331 6, I 7, m 8, U+0303 9, U+0330 10.
    let base = "k:: o\u{302}\u{331}Im\u{303}\u{330}::"
    let slice = base.dropFirst(3)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: String.CompareOptions = [
        .regularExpression, .anchored, .caseInsensitive, .diacriticInsensitive, .widthInsensitive, .backwards,
    ]
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("en_US", Locale(identifier: "en_US")),
        ("tr_TR", Locale(identifier: "tr_TR")),
    ]
    let patterns: [(String, String)] = [
        ("dot", "."),
        ("firstMark", "\u{302}"),
        ("marksAndSmallI", "\u{302}\u{331}i"),
        ("letterAfterMarks", "i"),
        ("lastBaseAndMark", "m\u{303}"),
    ]
    for (localeName, locale) in locales {
        for (name, pattern) in patterns {
            let found = slice.range(of: pattern, options: options, range: at(5)..<at(10), locale: locale)
            r.record("\(localeName) \(name)", off(found))
        }
    }
}
