// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_grapheme_end(_ r: Recorder) {
    let whole = "pq\u{1F680}\u{301}\u{323}st"
    let slice = whole.dropFirst(1)
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    let sets: [(String, CharacterSet)] = [
        ("scalar", CharacterSet(charactersIn: "\u{1F680}")),
        ("marks", CharacterSet(charactersIn: "\u{301}\u{323}")),
        ("others", CharacterSet(charactersIn: "t").inverted),
    ]
    for upper in [4, 5] {
        for (key, set) in sets {
            r.record("to\(upper) " + key, off(slice.rangeOfCharacter(from: set, options: [.anchored, .backwards], range: at(3)..<at(upper))))
        }
    }
}
