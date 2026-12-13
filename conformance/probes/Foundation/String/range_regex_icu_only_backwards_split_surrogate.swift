// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_icu_only_backwards_split_surrogate(_ r: Recorder) {
    // UTF-16: a 3, U+10400 4-5, b 6, U+10428 7-8, - 9.
    let base = "zz-a\u{10400}b\u{10428}-"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let forward: String.CompareOptions = [.regularExpression, .caseInsensitive]
    let options: [(String, String.CompareOptions)] = [
        ("forward", forward),
        ("backwards", forward.union(.backwards)),
        ("anchoredBackwards", forward.union([.anchored, .backwards])),
    ]
    // Every pattern has a set intersection with a Block property.
    // name, pattern
    let patterns: [(String, String)] = [
        ("basicLatin", "[\\p{L}&&\\p{Block=Basic_Latin}]"),
        ("deseret", "[\\p{L}&&\\p{Block=Deseret}]"),
        ("basicLatinAtEnd", "[\\p{L}&&\\p{Block=Basic_Latin}]$"),
        ("basicLatinBeforeDeseret", "[\\p{L}&&\\p{Block=Basic_Latin}](?=[\\p{L}&&\\p{Block=Deseret}])"),
        ("highSurrogate", "[\\p{Cs}&&\\p{Block=High_Surrogates}]"),
    ]
    // Upper bounds 5 and 8 are between the two halves of a surrogate pair.
    let ranges: [(String, Int, Int)] = [
        ("beforeFirst", 3, 4),
        ("insideFirst", 3, 5),
        ("afterFirst", 3, 6),
        ("insideSecond", 3, 8),
        ("afterSecond", 3, 9),
    ]
    for (optionName, option) in options {
        for (rangeName, lower, upper) in ranges {
            for (name, pattern) in patterns {
                let found = slice.range(of: pattern, options: option, range: at(lower)..<at(upper), locale: nil)
                r.record("\(optionName) \(rangeName) \(name)", off(found))
            }
        }
    }
}
