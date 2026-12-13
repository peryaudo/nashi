// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_supplementary_mark_end(_ r: Recorder) {
    let whole = "pq\u{1F600}\u{1F680}\u{301}st"
    let slice = whole.dropFirst(1)
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    let sets: [(String, CharacterSet)] = [
        ("first", CharacterSet(charactersIn: "\u{1F600}")),
        ("next", CharacterSet(charactersIn: "\u{1F680}")),
        ("last", CharacterSet(charactersIn: "\u{301}")),
        ("notFirst", CharacterSet(charactersIn: "\u{1F600}").inverted),
        ("notLast", CharacterSet(charactersIn: "\u{301}").inverted),
    ]
    let directions: [(String, String.CompareOptions)] = [
        ("forward", []),
        ("forwardAnchored", [.anchored]),
        ("backwards", [.backwards]),
        ("backwardsAnchored", [.anchored, .backwards]),
    ]
    for upper in [6, 7] {
        for (setName, set) in sets {
            for (direction, options) in directions {
                let found = slice.rangeOfCharacter(from: set, options: options, range: at(3)..<at(upper))
                let offsets = found.map {
                    [$0.lowerBound.utf16Offset(in: whole), $0.upperBound.utf16Offset(in: whole)]
                }
                r.record("to\(upper) \(setName) \(direction)", offsets)
            }
        }
    }
}
