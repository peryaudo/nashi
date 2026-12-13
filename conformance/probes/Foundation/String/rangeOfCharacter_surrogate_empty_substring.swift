// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_empty_substring(_ r: Recorder) {
    let whole = "qx\u{1F9ED}by"
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    let range = at(3)..<at(3)
    let others = CharacterSet(charactersIn: "b").inverted
    let scalar = CharacterSet(charactersIn: "\u{1F9ED}")
    let options: [(String, String.CompareOptions)] = [
        ("forward", []), ("backward", .backwards),
        ("anchored", .anchored), ("anchoredBackward", [.anchored, .backwards]),
    ]
    let slice = whole.dropFirst(1)
    for (name, o) in options {
        r.record(name + "Inverted", off(slice.rangeOfCharacter(from: others, options: o, range: range)))
        r.record(name + "Scalar", off(slice.rangeOfCharacter(from: scalar, options: o, range: range)))
    }
}
