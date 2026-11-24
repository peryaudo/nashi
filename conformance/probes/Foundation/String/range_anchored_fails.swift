// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_anchored_fails(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "xyz"
    r.record("forwards", off(text.range(of: "yz", options: .anchored), text))
    r.record("backwards", off(text.range(of: "xy", options: [.anchored, .backwards]), text))
}
