// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_zwj_end_other(_ r: Recorder) {
    // name, string, trailing surrogate of the first emoji, upper bounds (UTF-16 offsets)
    let subjects: [(String, String, Int, [Int])] = [
        ("adjacent", "jk\u{1F680}\u{1F468}\u{200D}\u{1F680}vw", 3, [7, 8]),
        ("separated", "jk\u{1F33F}nn\u{1F468}\u{200D}\u{1F373}vw", 3, [8, 9]),
    ]
    let sets: [(String, CharacterSet)] = [
        ("first", CharacterSet(charactersIn: "\u{1F680}\u{1F33F}")),
        ("notFirst", CharacterSet(charactersIn: "\u{1F680}\u{1F33F}").inverted),
        ("inner", CharacterSet(charactersIn: "\u{1F468}")),
        ("joiner", CharacterSet(charactersIn: "\u{200D}")),
    ]
    let directions: [(String, String.CompareOptions)] = [
        ("forward", []),
        ("forwardAnchored", [.anchored]),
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
