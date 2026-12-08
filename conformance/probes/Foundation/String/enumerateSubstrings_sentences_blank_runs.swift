// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_sentences_blank_runs(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "Hi there.   Next one?\nLast"
    var substrings: [String] = []
    var ranges: [[Int]] = []
    var enclosing: [[Int]] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .bySentences) { substring, range, outer, _ in
        substrings.append(substring ?? "<nil>")
        ranges.append(off(range, text) ?? [])
        enclosing.append(off(outer, text) ?? [])
    }
    r.record("substrings", substrings)
    r.record("ranges", ranges)
    r.record("enclosing", enclosing)
}
