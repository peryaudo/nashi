// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_both_ends_other(_ r: Recorder) {
    let whole = "jkw\u{1D11E}\u{10348}pz"
    let slice = whole.dropFirst(1)
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    let range = at(4)..<at(6)
    let others = CharacterSet(charactersIn: "p").inverted
    let first = CharacterSet(charactersIn: "\u{1D11E}")
    let last = CharacterSet(charactersIn: "\u{10348}")
    r.record("others", off(slice.rangeOfCharacter(from: others, options: [.anchored, .backwards], range: range)))
    r.record("first", off(slice.rangeOfCharacter(from: first, options: [.anchored, .backwards], range: range)))
    r.record("last", off(slice.rangeOfCharacter(from: last, options: [.anchored, .backwards], range: range)))
}
