// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_noncomposing_end(_ r: Recorder) {
    // q has no precomposed form with U+0301 or U+0323. The search starts at UTF-16 offset 3,
    // the trailing surrogate. Upper bounds fall after q and between the two marks.
    let inputs: [(String, String, [Int])] = [
        ("adjacent", "pp\u{1F40C}q\u{301}\u{323}mm", [5, 6]),
        ("separated", "pp\u{1F40C}bq\u{301}\u{323}mm", [6, 7]),
    ]
    let listed = CharacterSet(charactersIn: "\u{1F40C}q")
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
                    let found = slice.rangeOfCharacter(from: set, options: option, range: at(3)..<at(upper))
                    r.record("\(name) to\(upper) \(setName) \(optionName)", off(found))
                }
            }
        }
    }
}
