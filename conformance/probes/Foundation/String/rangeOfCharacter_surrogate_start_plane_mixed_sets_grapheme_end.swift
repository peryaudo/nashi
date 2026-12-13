// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_plane_mixed_sets_grapheme_end(_ r: Recorder) {
    // "pp", a snail (UTF-16 2..<4), one grapheme with the BMP starter q, "mm". The receiver drops
    // one p, the search starts at the trailing surrogate, and the upper bound is inside the grapheme.
    let inputs: [(String, String, [Int])] = [
        ("marks", "q\u{301}\u{323}", [5, 6]),
        ("zwjMark", "q\u{200D}\u{301}", [5, 6]),
    ]
    // Only the snail occurs before the upper bound; z is nowhere and m only after the bound.
    let members: [(String, String)] = [
        ("single", "\u{1F40C}"),
        ("twoSamePlane", "\u{1F40C}\u{1F40D}"),
        ("twoPlanes", "\u{1F40C}\u{20BB7}"),
        ("absentBMP", "\u{1F40C}z"),
        ("laterBMP", "\u{1F40C}m"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("forward", []),
        ("anchored", .anchored),
        ("backwards", .backwards),
        ("anchoredBackwards", [.anchored, .backwards]),
    ]
    for (name, grapheme, uppers) in inputs {
        let whole = "pp\u{1F40C}" + grapheme + "mm"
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
                        let found = slice.rangeOfCharacter(from: tested, options: option, range: at(3)..<at(upper))
                        r.record("\(name) to\(upper) \(setName) \(inverseName) \(optionName)", off(found))
                    }
                }
            }
        }
    }
}
