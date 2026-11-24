// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_non_bmp_backwards(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "\u{1F680}x\u{1F680}y"
    r.record("range", off(text.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{1F680}"), options: .backwards), text))
}
