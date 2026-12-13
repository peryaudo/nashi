// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_precomposed_other(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let pre = "x\u{F1}x"
    let dec = "xn\u{303}x"
    r.record("baseInPrecomposed", off(pre.rangeOfCharacter(from: CharacterSet(charactersIn: "n")), pre))
    r.record("precomposedInDecomposed", off(dec.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{F1}")), dec))
    r.record("markInDecomposed", off(dec.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{303}")), dec))
    r.record("baseInDecomposed", off(dec.rangeOfCharacter(from: CharacterSet(charactersIn: "n")), dec))
}
