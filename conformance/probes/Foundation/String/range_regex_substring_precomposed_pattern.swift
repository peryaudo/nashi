// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_substring_precomposed_pattern(_ r: Recorder) {
    let base = "zzab cafe\u{301}! xy"
    let slice = base.dropFirst(2)
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    let options: [(String, String.CompareOptions)] = [
        ("regex", [.regularExpression]),
        ("ci", [.regularExpression, .caseInsensitive]),
        ("anchored", [.regularExpression, .anchored]),
        ("anchoredCI", [.regularExpression, .anchored, .caseInsensitive]),
    ]
    for (name, option) in options {
        for start in [5, 4] {
            let range = at(start)..<at(13)
            r.record("\(name) from\(start) sameCase", off(slice.range(of: "caf\u{E9}", options: option, range: range)))
            r.record("\(name) from\(start) otherCase", off(slice.range(of: "CAF\u{C9}", options: option, range: range)))
        }
    }
}
