// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_composed_literal_vs_decomposed(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "ab cafe\u{301}!"
    r.record("composed", off(text.range(of: "caf\u{E9}", options: .regularExpression), text))
    r.record("decomposedPattern", off("ab caf\u{E9}!".range(of: "cafe\u{301}", options: .regularExpression), "ab caf\u{E9}!"))
    r.record("dot", off(text.range(of: "caf.", options: .regularExpression), text))
    r.record("dotThenBang", off(text.range(of: "caf.!", options: .regularExpression), text))
    r.record("baseOnly", off(text.range(of: "cafe", options: .regularExpression), text))
}
