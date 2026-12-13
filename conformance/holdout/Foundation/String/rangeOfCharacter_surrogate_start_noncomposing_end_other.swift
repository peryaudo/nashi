// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_noncomposing_end_other(_ r: Recorder) {
    let inputs: [(String, String, [Int])] = [
        ("adjacent", "t\u{1F9ED}v\u{302}\u{30A}zz", [4, 5]),
        ("separated", "t\u{1F9ED}-v\u{302}\u{30A}zz", [5, 6]),
    ]
    let listed = CharacterSet(charactersIn: "\u{1F9ED}v")
    let sets: [(String, CharacterSet)] = [("listed", listed), ("inverse", listed.inverted)]
    let options: [(String, String.CompareOptions)] = [
        ("forward", []),
        ("anchored", .anchored),
        ("backwards", .backwards),
        ("anchoredBackwards", [.anchored, .backwards]),
    ]
    for (name, whole, uppers) in inputs {
        let slice = whole.dropFirst(1)
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        for upper in uppers {
            for (setName, set) in sets {
                for (optionName, option) in options {
                    let found = slice.rangeOfCharacter(from: set, options: option, range: at(2)..<at(upper))
                    r.record("\(name) to\(upper) \(setName) \(optionName)", off(found))
                }
            }
        }
    }
}
