// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_surrogate_both_ends_separated(_ r: Recorder) {
    let whole = "qx\u{1F9ED}m\u{1F9EA}by"
    let slice = whole.dropFirst(1)
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: whole), range.upperBound.utf16Offset(in: whole)]
    }
    func at(_ n: Int) -> String.Index { whole.utf16.index(whole.startIndex, offsetBy: n) }
    let range = at(3)..<at(6)
    let others = CharacterSet(charactersIn: "b").inverted
    let first = CharacterSet(charactersIn: "\u{1F9ED}")
    let middle = CharacterSet(charactersIn: "m")
    let last = CharacterSet(charactersIn: "\u{1F9EA}")
    r.record("others", off(slice.rangeOfCharacter(from: others, options: [.anchored, .backwards], range: range)))
    r.record("first", off(slice.rangeOfCharacter(from: first, options: [.anchored, .backwards], range: range)))
    r.record("middle", off(slice.rangeOfCharacter(from: middle, options: [.anchored, .backwards], range: range)))
    r.record("last", off(slice.rangeOfCharacter(from: last, options: [.anchored, .backwards], range: range)))
}
