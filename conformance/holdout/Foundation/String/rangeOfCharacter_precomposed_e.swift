// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_precomposed_e(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    r.record("precomposedText", off("\u{E9}t\u{E9}".rangeOfCharacter(from: CharacterSet(charactersIn: "e")), "\u{E9}t\u{E9}"))
    r.record("decomposedText", off("te\u{301}".rangeOfCharacter(from: CharacterSet(charactersIn: "\u{E9}")), "te\u{301}"))
}
