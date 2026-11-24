// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_substring_not_required(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "one two"
    var substrings: [String] = []
    var ranges: [[Int]] = []
    var enclosing: [[Int]] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: [.byWords, .substringNotRequired]) { substring, range, outer, _ in
        substrings.append(substring ?? "<nil>")
        ranges.append(off(range, text) ?? [])
        enclosing.append(off(outer, text) ?? [])
    }
    r.record("substrings", substrings)
    r.record("ranges", ranges)
    r.record("enclosing", enclosing)
}
