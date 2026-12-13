// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_set_intersection_slice_other(_ r: Recorder) {
    // UTF-16: beta 4, U+0301 5, ; 6.
    let base = "qqq;\u{3B2}\u{301};;"
    let slice = base.dropFirst(3)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    // name, pattern
    let patterns: [(String, String)] = [
        ("literalLetter", "\u{392}"),
        ("lettersInGreek", "[\\p{L}&&\\p{Block=Greek}]"),
        ("lettersInBasicLatin", "[\\p{L}&&\\p{Block=Basic_Latin}]"),
        ("lettersInLineBreak", "[\\p{L}&&\\p{Line_Break=Alphabetic}]"),
    ]
    let ends: [(String, Int)] = [("beforeMark", 5), ("afterMark", 6), ("oneFurther", 7)]
    for (endName, upper) in ends {
        for (name, pattern) in patterns {
            let found = slice.range(of: pattern, options: options, range: at(4)..<at(upper), locale: nil)
            r.record("\(endName) \(name)", off(found))
        }
    }
}
