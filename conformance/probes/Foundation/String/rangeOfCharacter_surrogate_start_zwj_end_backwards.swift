// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_zwj_end_backwards(_ r: Recorder) {
    // name, string, trailing surrogate of the first emoji, upper bounds (UTF-16 offsets)
    let subjects: [(String, String, Int, [Int])] = [
        ("adjacent", "pq\u{1F600}\u{1F469}\u{200D}\u{1F52C}st", 3, [6, 7]),
        ("separated", "pq\u{1F600}m\u{1F469}\u{200D}\u{1F52C}st", 3, [7, 8]),
    ]
    let sets: [(String, CharacterSet)] = [
        ("first", CharacterSet(charactersIn: "\u{1F600}")),
        ("notFirst", CharacterSet(charactersIn: "\u{1F600}").inverted),
        ("inner", CharacterSet(charactersIn: "\u{1F469}")),
        ("joiner", CharacterSet(charactersIn: "\u{200D}")),
    ]
    let directions: [(String, String.CompareOptions)] = [
        ("backwards", [.backwards]),
        ("backwardsAnchored", [.anchored, .backwards]),
    ]
    for (subject, whole, lower, uppers) in subjects {
        let slice = whole.dropFirst(1)
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        for upper in uppers {
            for (setName, set) in sets {
                for (direction, options) in directions {
                    let found = slice.rangeOfCharacter(from: set, options: options, range: at(lower)..<at(upper))
                    let offsets = found.map {
                        [$0.lowerBound.utf16Offset(in: whole), $0.upperBound.utf16Offset(in: whole)]
                    }
                    r.record("\(subject) to\(upper) \(setName) \(direction)", offsets)
                }
            }
        }
    }
}
