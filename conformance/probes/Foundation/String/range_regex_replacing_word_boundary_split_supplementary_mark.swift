// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_replacing_word_boundary_split_supplementary_mark(_ r: Recorder) {
    // UTF-16 of "q-ab" + X + "cd-z": a 2, b 3, X 4..<6, c 6, d 7.
    // U+1D167 and U+E0100 are supplementary combining marks; U+1F600 is a control.
    let adjacent: [(String, String)] = [
        ("tremolo", "\u{1D167}"), ("selector", "\u{E0100}"), ("emoji", "\u{1F600}"),
    ]
    let lower = ["\\bCD", "\\BCD", ".\\bCD", ".\\BCD"]
    let upper = ["AB\\b", "AB\\B", "AB.\\b", "AB.\\B"]
    // A bound at 5 splits X's surrogate pair; 6 and 4 are the scalar boundaries next to it.
    let ranges: [(String, Int, Int, [String])] = [
        ("splitLower", 5, 8, lower),
        ("afterX", 6, 8, lower),
        ("splitUpper", 2, 5, upper),
        ("beforeX", 2, 4, upper),
    ]
    let locales: [(String, Locale?)] = [("nil", nil), ("en_US", Locale(identifier: "en_US"))]
    let options: [(String, String.CompareOptions)] = [
        ("unanchored", [.regularExpression, .caseInsensitive]),
        ("anchored", [.regularExpression, .caseInsensitive, .anchored]),
    ]
    for (adjacentName, scalar) in adjacent {
        let base = "q-ab" + scalar + "cd-z"
        func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
        }
        for (rangeName, from, to, patterns) in ranges {
            let range = at(from)..<at(to)
            for (localeName, locale) in locales {
                for (optionName, option) in options {
                    for pattern in patterns {
                        let key = "\(adjacentName) \(rangeName) \(localeName) \(optionName) \(pattern)"
                        r.record(key + " search", off(base.range(of: pattern, options: option, range: range, locale: locale)))
                        let replaced = base.replacingOccurrences(of: pattern, with: "<$0>", options: option, range: range)
                        r.record(key + " replace", replaced.unicodeScalars.map { String($0.value, radix: 16) })
                    }
                }
            }
        }
    }
}
