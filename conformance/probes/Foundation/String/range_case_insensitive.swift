// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_case_insensitive(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "Hello World"
    r.record("sensitive", off(text.range(of: "WORLD"), text))
    r.record("insensitive", off(text.range(of: "WORLD", options: .caseInsensitive), text))
}
