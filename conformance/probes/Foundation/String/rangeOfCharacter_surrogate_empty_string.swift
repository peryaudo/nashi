// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_empty_string(_ r: Recorder) {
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
    func generic<S: StringProtocol>(_ s: S, _ set: CharacterSet, _ o: String.CompareOptions) -> Range<String.Index>? {
        s.rangeOfCharacter(from: set, options: o, range: range)
    }
    for (name, o) in options {
        r.record(name + "Inverted", off(whole.rangeOfCharacter(from: others, options: o, range: range)))
        r.record(name + "Scalar", off(whole.rangeOfCharacter(from: scalar, options: o, range: range)))
        r.record(name + "GenericInverted", off(generic(whole, others, o)))
        r.record(name + "GenericScalar", off(generic(whole, scalar, o)))
    }
}
