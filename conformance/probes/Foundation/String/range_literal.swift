// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_literal(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "cafe\u{301}!"
    r.record("precomposedSearch", off(text.range(of: "\u{E9}", options: .literal), text))
    r.record("sameScalars", off(text.range(of: "e\u{301}", options: .literal), text))
}
