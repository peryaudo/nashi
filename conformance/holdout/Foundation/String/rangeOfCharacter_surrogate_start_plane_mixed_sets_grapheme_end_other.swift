// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_plane_mixed_sets_grapheme_end_other(_ r: Recorder) {
    let inputs: [(String, String, [Int])] = [
        ("marks", "v\u{30A}\u{302}", [4, 5]),
        ("modifier", "\u{261D}\u{1F3FE}\u{302}", [4, 6]),
    ]
    let members: [(String, String)] = [
        ("twoSupplementary", "\u{1F9ED}\u{1D122}"),
        ("twoSupplementaryAndBMP", "\u{1F9ED}\u{2000B}w"),
        ("absentBMP", "\u{1F9ED}\u{416}"),
        ("earlierBMP", "\u{1F9ED}t"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("forward", []),
        ("anchored", .anchored),
        ("backwards", .backwards),
        ("anchoredBackwards", [.anchored, .backwards]),
    ]
    for (name, grapheme, uppers) in inputs {
        let whole = "t\u{1F9ED}" + grapheme + "zz"
        let slice = whole.dropFirst(1)
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        for upper in uppers {
            for (setName, characters) in members {
                let set = CharacterSet(charactersIn: characters)
                for (inverseName, tested) in [("listed", set), ("inverse", set.inverted)] {
                    for (optionName, option) in options {
                        let found = slice.rangeOfCharacter(from: tested, options: option, range: at(2)..<at(upper))
                        r.record("\(name) to\(upper) \(setName) \(inverseName) \(optionName)", off(found))
                    }
                }
            }
        }
    }
}
