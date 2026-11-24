// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_non_bmp(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "ab\u{1F600}c"
    r.record("range", off(text.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{1F600}")), text))
    r.record("otherEmoji", off(text.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{1F601}")), text))
}
