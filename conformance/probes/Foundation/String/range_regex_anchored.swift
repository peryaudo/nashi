// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_anchored(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "ab12"
    r.record("lettersAtStart", off(text.range(of: "[a-z]+", options: [.regularExpression, .anchored]), text))
    r.record("digitsNotAtStart", off(text.range(of: "[0-9]+", options: [.regularExpression, .anchored]), text))
}
