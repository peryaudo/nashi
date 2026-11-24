// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_anchored_backwards(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "prefix-body"
    r.record("matches", off(text.range(of: "body", options: [.anchored, .backwards]), text))
    r.record("earlierOnly", off(text.range(of: "prefix", options: [.anchored, .backwards]), text))
}
