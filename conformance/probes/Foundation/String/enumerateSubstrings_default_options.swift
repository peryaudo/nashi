// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_default_options(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "ab cd"
    var calls: [[Int]] = []
    var substrings: [String] = []
    text.enumerateSubstrings(in: ix(text, 1)..<ix(text, 4)) { substring, range, _, _ in
        substrings.append(substring ?? "<nil>")
        calls.append(off(range, text) ?? [])
    }
    r.record("ranges", calls)
    r.record("substrings", substrings)
}
