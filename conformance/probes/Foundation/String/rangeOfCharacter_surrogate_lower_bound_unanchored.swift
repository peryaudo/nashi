// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_lower_bound_unanchored(_ r: Recorder) {
    // UTF-16: p 0, q 1, pair 2..<4, m 4, n 5.
    let whole = "pq\u{1F680}mnst"
    let slice = whole.dropFirst()
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    let scalar = CharacterSet(charactersIn: "\u{1F680}")
    let sets: [(String, CharacterSet)] = [("scalar", scalar), ("inverse", scalar.inverted)]
    let options: [(String, String.CompareOptions)] = [("forward", []), ("backwards", .backwards)]
    // 2 is the leading surrogate, 3 the trailing one. Up to 4 the range holds nothing after the pair.
    for lower in [2, 3] {
        for upper in [4, 6] {
            for (setName, set) in sets {
                for (optionName, option) in options {
                    let found = slice.rangeOfCharacter(from: set, options: option, range: at(lower)..<at(upper))
                    r.record("\(lower)to\(upper) \(setName) \(optionName)", off(found))
                }
            }
        }
    }
}
