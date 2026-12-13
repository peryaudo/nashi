// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_empty_other(_ r: Recorder) {
    let whole = "mnw\u{1D11E}kp"
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    let range = at(4)..<at(4)
    let others = CharacterSet(charactersIn: "k").inverted
    let scalar = CharacterSet(charactersIn: "\u{1D11E}")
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
