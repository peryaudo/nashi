// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_zwj_sequence(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "\u{1F468}\u{200D}\u{1F469}"
    r.record("firstPerson", off(text.range(of: "\u{1F468}"), text))
    r.record("literalFirstPerson", off(text.range(of: "\u{1F468}", options: .literal), text))
}
