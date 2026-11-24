// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_anchored(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "7up"
    r.record("matches", off(text.rangeOfCharacter(from: .decimalDigits, options: .anchored), text))
    r.record("laterOnly", off(text.rangeOfCharacter(from: .letters, options: .anchored), text))
}
