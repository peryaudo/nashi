// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_replacing_word_boundary_combining_adjacent(_ r: Recorder) {
    // UTF-16 of "q-ab" + X + "cd-z": a 2, b 3, X 4, c 5, d 6.
    let adjacent: [(String, String)] = [("acute", "\u{301}"), ("joiner", "\u{200D}")]
    let lower = ["\\bCD", "\\BCD", ".\\bCD", ".\\BCD"]
    let upper = ["AB\\b", "AB\\B", "AB.\\b", "AB.\\B"]
    // Where X lies relative to the search range.
    let ranges: [(String, Int, Int, [String])] = [
        ("beforeLower", 5, 7, lower),
        ("insideLower", 4, 7, lower),
        ("afterUpper", 2, 4, upper),
        ("insideUpper", 2, 5, upper),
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
