// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_non_bmp(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "a\u{1F600}b\u{1F600}"
    r.record("range", off(text.range(of: "\u{1F600}"), text))
    r.record("after", off(text.range(of: "b"), text))
}
