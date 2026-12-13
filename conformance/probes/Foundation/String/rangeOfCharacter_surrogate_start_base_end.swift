// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_base_end(_ r: Recorder) {
    // UTF-16: pair 2..<4, e 4, U+0301 5, U+0323 6, m 7.
    let whole = "vv\u{1F40C}e\u{301}\u{323}mm"
    let slice = whole.dropFirst(1)
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    let both = CharacterSet(charactersIn: "\u{1F40C}e")
    let sets: [(String, CharacterSet)] = [("scalarAndBase", both), ("inverse", both.inverted)]
    let options: [(String, String.CompareOptions)] = [
        ("forward", []),
        ("anchored", .anchored),
        ("backwards", .backwards),
        ("anchoredBackwards", [.anchored, .backwards]),
    ]
    // The search starts at the trailing surrogate; 5 is after the base, 6 between the marks.
    for upper in [5, 6] {
        for (setName, set) in sets {
            for (optionName, option) in options {
                let found = slice.rangeOfCharacter(from: set, options: option, range: at(3)..<at(upper))
                r.record("to\(upper) \(setName) \(optionName)", off(found))
            }
        }
    }
}
