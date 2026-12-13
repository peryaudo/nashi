// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_icu_only_backwards_split_surrogate_other(_ r: Recorder) {
    // UTF-16: Q 2, U+1D400 3-4, r 5, U+1D401 6-7, ! 8.
    let base = "k Q\u{1D400}r\u{1D401}!"
    let slice = base.dropFirst(1)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: String.CompareOptions = [.regularExpression, .caseInsensitive, .backwards]
    // name, pattern
    let patterns: [(String, String)] = [
        ("latin", "[\\p{L}&&\\p{Block=Basic_Latin}]"),
        ("math", "[\\p{L}&&\\p{Block=Mathematical_Alphanumeric_Symbols}]"),
        ("latinAtEnd", "[\\p{L}&&\\p{Block=Basic_Latin}]$"),
    ]
    let uppers: [(String, Int)] = [("insideFirst", 4), ("insideSecond", 7), ("afterSecond", 8)]
    for (rangeName, upper) in uppers {
        for (name, pattern) in patterns {
            let found = slice.range(of: pattern, options: options, range: at(2)..<at(upper), locale: nil)
            r.record("\(rangeName) \(name)", off(found))
        }
    }
}
