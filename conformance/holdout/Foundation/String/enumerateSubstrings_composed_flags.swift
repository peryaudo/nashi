// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_composed_flags(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "\u{1F1EF}\u{1F1F5}\u{1F468}\u{200D}\u{1F469}u\u{308}"
    var substrings: [String] = []
    var ranges: [[Int]] = []
    var enclosing: [[Int]] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .byComposedCharacterSequences) { substring, range, outer, _ in
        substrings.append(substring ?? "<nil>")
        ranges.append(off(range, text) ?? [])
        enclosing.append(off(outer, text) ?? [])
    }
    r.record("substrings", substrings)
    r.record("ranges", ranges)
    r.record("enclosing", enclosing)
}
