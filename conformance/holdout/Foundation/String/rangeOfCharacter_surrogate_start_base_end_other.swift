// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_base_end_other(_ r: Recorder) {
    // UTF-16: pair 3..<5, n 5, U+0303 6, U+0331 7, k 8.
    let whole = "hij\u{1F3B2}n\u{303}\u{331}kk"
    let slice = whole.dropFirst(2)
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    let both = CharacterSet(charactersIn: "\u{1F3B2}n")
    let sets: [(String, CharacterSet)] = [("scalarAndBase", both), ("inverse", both.inverted)]
    let options: [(String, String.CompareOptions)] = [
        ("forward", []),
        ("anchored", .anchored),
        ("backwards", .backwards),
        ("anchoredBackwards", [.anchored, .backwards]),
    ]
    for upper in [6, 7] {
        for (setName, set) in sets {
            for (optionName, option) in options {
                let found = slice.rangeOfCharacter(from: set, options: option, range: at(4)..<at(upper))
                r.record("to\(upper) \(setName) \(optionName)", off(found))
            }
        }
    }
}
