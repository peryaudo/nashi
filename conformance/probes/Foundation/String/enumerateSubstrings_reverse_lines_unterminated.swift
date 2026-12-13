// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_reverse_lines_unterminated(_ r: Recorder) {
    let text = "top\r\nmid\nend"
    func off(_ range: Range<String.Index>) -> [Int] {
        [range.lowerBound.utf16Offset(in: text), range.upperBound.utf16Offset(in: text)]
    }
    var substrings: [String] = []
    var ranges: [[Int]] = []
    var enclosing: [[Int]] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: [.byLines, .reverse]) { substring, range, outer, _ in
        substrings.append(substring ?? "<nil>")
        ranges.append(off(range))
        enclosing.append(off(outer))
    }
    r.record("substrings", substrings)
    r.record("ranges", ranges)
    r.record("enclosing", enclosing)
}
