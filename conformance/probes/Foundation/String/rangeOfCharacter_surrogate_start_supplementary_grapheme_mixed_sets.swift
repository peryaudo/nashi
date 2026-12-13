// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_supplementary_grapheme_mixed_sets(_ r: Recorder) {
    // "pp", a snail (UTF-16 2..<4), one grapheme with a supplementary starter at 4..<6, "mm".
    // The receiver drops one p and the search starts at the snail's trailing surrogate.
    // Each upper bound is inside the grapheme.
    let inputs: [(String, String, [Int])] = [
        ("marks", "\u{1F680}\u{301}\u{323}", [5, 6, 7]),
        ("zwj", "\u{1F469}\u{200D}\u{1F692}", [6, 7, 8]),
        ("flag", "\u{1F1EF}\u{1F1F5}", [5, 6, 7]),
    ]
    for (name, grapheme, uppers) in inputs {
        let starter = String(grapheme.unicodeScalars.first!)
        let members: [(String, String)] = [
            ("snail", "\u{1F40C}"),
            ("starter", starter),
            ("snailAndStarter", "\u{1F40C}" + starter),
            ("snailAndAbsentBMP", "\u{1F40C}z"),
            ("snailAndInnerBMP", "\u{1F40C}\u{301}\u{200D}"),
            ("starterAndLaterBMP", starter + "m"),
        ]
        let whole = "pp\u{1F40C}" + grapheme + "mm"
        let slice = whole.dropFirst(1)
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        let options: [(String, String.CompareOptions)] = [
            ("forward", []),
            ("anchored", .anchored),
            ("backwards", .backwards),
            ("anchoredBackwards", [.anchored, .backwards]),
        ]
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
