// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_anchored_backwards(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "up7"
    r.record("matches", off(text.rangeOfCharacter(from: .decimalDigits, options: [.anchored, .backwards]), text))
    r.record("earlierOnly", off(text.rangeOfCharacter(from: .letters, options: [.anchored, .backwards]), text))
}
