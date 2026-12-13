// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_regional_indicator_unanchored_other(_ r: Recorder) {
    let inputs: [(String, String, [Int])] = [
        ("adjacent", "klm\u{1D11E}\u{1F1EB}\u{1F1F7}n", [6, 7, 8]),
        ("separated", "klm\u{1D11E}de\u{1F1EB}\u{1F1F7}n", [8, 9, 10]),
    ]
    let sets: [(String, CharacterSet)] = [
        ("all", CharacterSet(charactersIn: "q").inverted),
        ("lowerPair", CharacterSet(charactersIn: "\u{1D11E}")),
        ("firstIndicator", CharacterSet(charactersIn: "\u{1F1EB}")),
        ("secondIndicator", CharacterSet(charactersIn: "\u{1F1F7}")),
    ]
    let choices: [(String, String.CompareOptions)] = [("forward", []), ("backwards", [.backwards])]
    for (name, whole, uppers) in inputs {
        let slice = whole.dropFirst(2)
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        for upper in uppers {
            for (setName, set) in sets {
                for (direction, options) in choices {
                    r.record("\(name) to\(upper) \(setName) \(direction)",
                             off(slice.rangeOfCharacter(from: set, options: options, range: at(4)..<at(upper))))
                }
            }
        }
    }
}
