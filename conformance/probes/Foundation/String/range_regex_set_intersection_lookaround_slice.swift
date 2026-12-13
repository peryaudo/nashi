// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_set_intersection_lookaround_slice(_ r: Recorder) {
    // UTF-16: x 3, a 4, U+0308 5, - 6.
    let base = "zz-xa\u{308}--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    let latin = "[\\p{L}&&\\p{Block=Basic_Latin}]"
    let greek = "[\\p{L}&&\\p{Block=Greek}]"
    // name, pattern. The x and the mark can both lie outside the search range.
    let patterns: [(String, String)] = [
        ("behind", "(?<=X)" + latin),
        ("notBehind", "(?<!X)" + latin),
        ("aheadMark", latin + "(?=\\u0308)"),
        ("notAheadMark", latin + "(?!\\u0308)"),
        ("behindAheadMark", "(?<=X)" + latin + "(?=\\u0308)"),
        ("behindNotAheadMark", "(?<=X)" + latin + "(?!\\u0308)"),
        ("greekBehind", "(?<=X)" + greek),
    ]
    let ends: [(String, Int)] = [("beforeMark", 5), ("afterMark", 6), ("oneFurther", 7)]
    for (endName, upper) in ends {
        for (name, pattern) in patterns {
            let found = slice.range(of: pattern, options: options, range: at(4)..<at(upper), locale: nil)
            r.record("\(endName) \(name)", off(found))
        }
    }
}
