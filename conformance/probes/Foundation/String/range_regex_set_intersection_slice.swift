// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_set_intersection_slice(_ r: Recorder) {
    // UTF-16: a 3, U+0308 4, - 5.
    let base = "zz-a\u{308}--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    // name, pattern
    let patterns: [(String, String)] = [
        ("literalLetter", "A"),
        ("lettersInBasicLatin", "[\\p{L}&&\\p{Block=Basic_Latin}]"),
        ("lettersInGreek", "[\\p{L}&&\\p{Block=Greek}]"),
        ("lettersInWordBreak", "[\\p{L}&&\\p{Word_Break=ALetter}]"),
    ]
    let ends: [(String, Int)] = [("beforeMark", 4), ("afterMark", 5), ("oneFurther", 6)]
    for (endName, upper) in ends {
        for (name, pattern) in patterns {
            let found = slice.range(of: pattern, options: options, range: at(3)..<at(upper), locale: nil)
            r.record("\(endName) \(name)", off(found))
        }
    }
}
