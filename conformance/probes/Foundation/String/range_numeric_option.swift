// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_numeric_option(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "file007"
    r.record("range", off(text.range(of: "7", options: .numeric), text))
    r.record("wholeNumber", off(text.range(of: "file7", options: .numeric), text))
}
