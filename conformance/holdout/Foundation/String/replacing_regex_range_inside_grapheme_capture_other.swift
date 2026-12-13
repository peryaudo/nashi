// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_range_inside_grapheme_capture_other(_ r: Recorder) {
    // UTF-16: o 3, U+031B 4, U+0301 5, space 6, n 7, U+0303 8, u 9, comma 10, ñ 11, u 12.
    let base = "qq:o\u{31B}\u{301} n\u{303}u,\u{F1}u."
    let slice = base.dropFirst(1)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    let cases: [(String, String, String)] = [
        ("boundaryPrecomposed", "\\b(\u{D1})(U)", "[$2$1]"),
        ("precomposedBoundary", "(\u{D1}U)\\b", "[$0]"),
        ("nonBoundaryDecomposed", "\\B(N\u{303})(U)", "[$2$1]"),
        ("boundaryReorderedMarks", "\\b(\u{301}\u{31B})", "[$1]"),
        ("reorderedMarksBoundary", "(\u{301})(\u{31B})\\b", "[$2$1]"),
        ("toneMarkBoundary", "(\u{341})\\b", "[$1]"),
    ]
    for lower in [3, 4, 5, 8] {
        for (name, pattern, template) in cases {
            let result = slice.replacingOccurrences(
                of: pattern, with: template, options: [.regularExpression, .caseInsensitive],
                range: at(lower)..<at(14))
            r.record("from\(lower) \(name)", result.utf16.map { Int($0) })
        }
    }
}
