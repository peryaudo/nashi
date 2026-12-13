// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_receiver_in_pair_unanchored_other(_ r: Recorder) {
    // UTF-16: pair 3..<5, o 5, U+0302 6, U+0324 7, k 8.
    let whole = "rst\u{1F335}o\u{302}\u{324}kk"
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    // The receiver is requested from the trailing surrogate.
    let slice = whole[at(4)...]
    r.record("receiverStart", slice.startIndex.utf16Offset(in: whole))
    let both = CharacterSet(charactersIn: "\u{1F335}o")
    let sets: [(String, CharacterSet)] = [
        ("scalarAndBase", both),
        ("inverse", both.inverted),
        ("base", CharacterSet(charactersIn: "o")),
        ("marks", CharacterSet(charactersIn: "\u{302}\u{324}")),
    ]
    let options: [(String, String.CompareOptions)] = [("forward", []), ("backwards", .backwards)]
    // 6 is after the base, 7 between the marks.
    for upper in [6, 7] {
        for (setName, set) in sets {
            for (optionName, option) in options {
                let found = slice.rangeOfCharacter(from: set, options: option, range: at(4)..<at(upper))
                r.record("to\(upper) \(setName) \(optionName)", off(found))
            }
        }
    }
}
