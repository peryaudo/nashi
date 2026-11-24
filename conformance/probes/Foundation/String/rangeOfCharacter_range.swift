// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_range(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "1a2b3c"
    r.record("range", off(text.rangeOfCharacter(from: .decimalDigits, range: ix(text, 1)..<text.endIndex), text))
    r.record("emptyRange", off(text.rangeOfCharacter(from: .decimalDigits, range: ix(text, 2)..<ix(text, 2)), text))
}
