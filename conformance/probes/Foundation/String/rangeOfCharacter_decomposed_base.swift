// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_decomposed_base(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "xu\u{308}y"
    r.record("base", off(text.rangeOfCharacter(from: CharacterSet(charactersIn: "u")), text))
    r.record("mark", off(text.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{308}")), text))
}
