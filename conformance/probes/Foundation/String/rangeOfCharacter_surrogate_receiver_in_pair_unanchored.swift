// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_receiver_in_pair_unanchored(_ r: Recorder) {
    // UTF-16: pair 2..<4, e 4, U+0301 5, U+0323 6, m 7.
    let whole = "pq\u{1F680}e\u{301}\u{323}mm"
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    // The receiver is requested from the trailing surrogate.
    let slice = whole[at(3)...]
    r.record("receiverStart", slice.startIndex.utf16Offset(in: whole))
    let both = CharacterSet(charactersIn: "\u{1F680}e")
    let sets: [(String, CharacterSet)] = [
        ("scalarAndBase", both),
        ("inverse", both.inverted),
        ("base", CharacterSet(charactersIn: "e")),
        ("marks", CharacterSet(charactersIn: "\u{301}\u{323}")),
    ]
    let options: [(String, String.CompareOptions)] = [("forward", []), ("backwards", .backwards)]
    // 5 is after the base, 6 between the marks.
    for upper in [5, 6] {
        for (setName, set) in sets {
            for (optionName, option) in options {
                let found = slice.rangeOfCharacter(from: set, options: option, range: at(3)..<at(upper))
                r.record("to\(upper) \(setName) \(optionName)", off(found))
            }
        }
    }
}
