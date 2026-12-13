// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_start_other(_ r: Recorder) {
    let whole = "mn\u{1D11E}kp"
    let slice = whole.dropFirst(1)
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    let range = at(3)..<at(4)
    let others = CharacterSet(charactersIn: "k").inverted
    let scalar = CharacterSet(charactersIn: "\u{1D11E}")
    r.record("inverted", off(slice.rangeOfCharacter(from: others, options: [.anchored, .backwards], range: range)))
    r.record("scalar", off(slice.rangeOfCharacter(from: scalar, options: [.anchored, .backwards], range: range)))
}
