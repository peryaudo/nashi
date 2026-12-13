// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_lookbehind_before_lower_bound(_ r: Recorder) {
    // The slice is "aBaBq"; the two z's before it are in the receiver's base only.
    let whole = "zzaBaBq"
    let slice = whole.dropFirst(2)
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    let cases: [(String, String, Int)] = [
        ("inSlice", "(?<=A)b", 3),
        ("inSliceNegated", "(?<!A)b", 3),
        ("inSliceVariable", "(?<=x?A)b", 3),
        ("outsideSlice", "(?<=Z)a", 2),
        ("outsideSliceNegated", "(?<!Z)a", 2),
    ]
    let choices: [(String, String.CompareOptions)] = [
        ("anchored", [.regularExpression, .caseInsensitive, .anchored]),
        ("unanchored", [.regularExpression, .caseInsensitive]),
    ]
    for (name, pattern, lower) in cases {
        for (choice, options) in choices {
            let found = slice.range(of: pattern, options: options, range: at(lower)..<at(7))
            r.record("\(name) \(choice) search", found.map {
                [$0.lowerBound.utf16Offset(in: whole), $0.upperBound.utf16Offset(in: whole)]
            })
            r.record("\(name) \(choice) replace",
                     slice.replacingOccurrences(of: pattern, with: "_", options: options, range: at(lower)..<at(7)))
        }
    }
}
