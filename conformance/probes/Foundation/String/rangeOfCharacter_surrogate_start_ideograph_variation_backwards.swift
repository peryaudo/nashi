// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_ideograph_variation_backwards(_ r: Recorder) {
    // "pp", a snail (UTF-16 2..<4), an ideograph (4..<6), a variation selector from 6, "mm".
    // The search starts at the snail's trailing surrogate. The upper bounds split the
    // ideograph, follow it, split a supplementary selector, or follow the selector.
    let selectors: [(String, String, [Int])] = [
        ("supplementarySelector", "\u{E0100}", [5, 6, 7, 8]),
        ("bmpSelector", "\u{FE00}", [5, 6, 7]),
    ]
    for (name, selector, uppers) in selectors {
        let whole = "pp\u{1F40C}\u{20BB7}" + selector + "mm"
        func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
        func off(_ range: Range<String.Index>?) -> [Int]? {
            guard let range else { return nil }
            return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
        }
        let mixed = CharacterSet(charactersIn: "\u{1F40C}\u{20BB7}" + selector + "z")
        let sets: [(String, CharacterSet)] = [
            ("letters", .letters),
            ("notLetters", CharacterSet.letters.inverted),
            ("mixed", mixed),
            ("notMixed", mixed.inverted),
        ]
        let receivers: [(String, Substring)] = [
            ("fromSecondP", whole.dropFirst(1)),
            ("fromInsidePair", whole[at(3)...]),
        ]
        for (receiverName, receiver) in receivers {
            for upper in uppers {
                for (setName, set) in sets {
                    let anchored = receiver.rangeOfCharacter(from: set, options: [.anchored, .backwards], range: at(3)..<at(upper))
                    r.record("\(name) \(receiverName) to\(upper) \(setName) anchoredBackwards", off(anchored))
                    let backwards = receiver.rangeOfCharacter(from: set, options: .backwards, range: at(3)..<at(upper))
                    r.record("\(name) \(receiverName) to\(upper) \(setName) backwards", off(backwards))
                }
            }
        }
    }
}
