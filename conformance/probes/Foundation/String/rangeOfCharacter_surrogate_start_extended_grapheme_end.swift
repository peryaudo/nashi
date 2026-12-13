// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_extended_grapheme_end(_ r: Recorder) {
    // Each string is "pp", a snail (UTF-16 2..<4), one grapheme with a BMP starter, "mm".
    // The receiver drops one p and the search starts at offset 3, the trailing surrogate.
    // name, grapheme, starter, upper bounds: each falls before a later scalar of the grapheme.
    let inputs: [(String, String, String, [Int])] = [
        ("markZwjMark", "q\u{301}\u{200D}\u{323}", "q", [5, 6, 7]),
        ("zwjMark", "q\u{200D}\u{301}", "q", [5, 6]),
        ("modifierMark", "\u{261D}\u{1F3FD}\u{301}", "\u{261D}", [5, 7]),
        ("markModifier", "\u{261D}\u{301}\u{1F3FD}", "\u{261D}", [5, 6]),
        ("selectorZwjEmoji", "\u{2764}\u{FE0F}\u{200D}\u{1F525}", "\u{2764}", [5, 6, 7]),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("forward", []),
        ("anchored", .anchored),
        ("backwards", .backwards),
        ("anchoredBackwards", [.anchored, .backwards]),
    ]
    for (name, grapheme, starter, uppers) in inputs {
        let whole = "pp\u{1F40C}" + grapheme + "mm"
        let slice = whole.dropFirst(1)
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        let pair = CharacterSet(charactersIn: "\u{1F40C}")
        let both = CharacterSet(charactersIn: "\u{1F40C}" + starter)
        let sets: [(String, CharacterSet)] = [
            ("pair", pair), ("pairAndStarter", both),
            ("notPair", pair.inverted), ("notPairOrStarter", both.inverted),
        ]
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
