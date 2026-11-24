// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_canonical_reverse(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "caf\u{E9}!"
    r.record("standard", off(text.range(of: "e\u{301}"), text))
    r.record("literal", off(text.range(of: "e\u{301}", options: .literal), text))
}
