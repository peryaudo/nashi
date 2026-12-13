// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_set_intersection_lookaround_slice_other(_ r: Recorder) {
    // UTF-16: q 4, o 5, U+0302 6, . 7.
    let base = "mm==qo\u{302}.."
    let slice = base.dropFirst(3)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    let letters = "[\\p{L}&&\\p{Word_Break=ALetter}]"
    let greek = "[\\p{L}&&\\p{Block=Greek}]"
    // name, pattern
    let patterns: [(String, String)] = [
        ("behind", "(?<=Q)" + letters),
        ("notBehind", "(?<!Q)" + letters),
        ("aheadMark", letters + "(?=\\u0302)"),
        ("notAheadMark", letters + "(?!\\u0302)"),
        ("behindAheadMark", "(?<=Q)" + letters + "(?=\\u0302)"),
        ("behindNotAheadMark", "(?<=Q)" + letters + "(?!\\u0302)"),
        ("greekAhead", greek + "(?=\\u0302)"),
    ]
    let ends: [(String, Int)] = [("beforeMark", 6), ("afterMark", 7), ("oneFurther", 8)]
    for (endName, upper) in ends {
        for (name, pattern) in patterns {
            let found = slice.range(of: pattern, options: options, range: at(5)..<at(upper), locale: nil)
            r.record("\(endName) \(name)", off(found))
        }
    }
}
