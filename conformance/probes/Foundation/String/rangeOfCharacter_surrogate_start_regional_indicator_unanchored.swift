// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_regional_indicator_unanchored(_ r: Recorder) {
    let inputs: [(String, String, [Int])] = [
        ("adjacent", "xy\u{1F600}\u{1F1EF}\u{1F1F5}z", [5, 6, 7]),
        ("separated", "xy\u{1F600}b\u{1F1EF}\u{1F1F5}z", [6, 7, 8]),
    ]
    let sets: [(String, CharacterSet)] = [
        ("all", CharacterSet(charactersIn: "q").inverted),
        ("lowerPair", CharacterSet(charactersIn: "\u{1F600}")),
        ("firstIndicator", CharacterSet(charactersIn: "\u{1F1EF}")),
        ("secondIndicator", CharacterSet(charactersIn: "\u{1F1F5}")),
    ]
    let choices: [(String, String.CompareOptions)] = [("forward", []), ("backwards", [.backwards])]
    for (name, whole, uppers) in inputs {
        let slice = whole.dropFirst(1)
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        for upper in uppers {
            for (setName, set) in sets {
                for (direction, options) in choices {
                    r.record("\(name) to\(upper) \(setName) \(direction)",
                             off(slice.rangeOfCharacter(from: set, options: options, range: at(3)..<at(upper))))
                }
            }
        }
    }
}
