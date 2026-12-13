// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_range_inside_grapheme_word_boundary(_ r: Recorder) {
    // UTF-16: a 3, U+0323 4, U+0302 5, space 6, e 7, U+0301 8, t 9, - 10, é 11, t 12, - 13.
    let base = "zz-a\u{323}\u{302} e\u{301}t-\u{E9}t-"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    // Offsets 4 and 5 are inside the grapheme at 3..<6, offset 8 inside the one at 7..<9.
    let lowers = [3, 4, 5, 7, 8]
    // name, pattern, template. U+0341 is canonically equivalent to U+0301.
    let cases: [(String, String, String)] = [
        ("boundaryPrecomposed", "\\b(\u{C9})(T)", "<$2|$1>"),
        ("precomposedBoundary", "(\u{C9}T)\\b", "<$1>"),
        ("nonBoundaryPrecomposed", "\\B(\u{C9})(T)", "<$2|$1>"),
        ("boundaryDecomposed", "\\b(E\u{301})(T)", "<$2|$1>"),
        ("boundaryReorderedMarks", "\\b(\u{302})(\u{323})", "<$2|$1>"),
        ("reorderedMarksBoundary", "(\u{302}\u{323})\\b", "<$1>"),
        ("storedMarksBoundary", "(\u{323}\u{302})\\b", "<$0>"),
        ("boundaryToneMark", "\\b(\u{341})(T)", "<$2|$1>"),
        ("nonBoundaryToneMark", "\\B(\u{341})(T)", "<$2|$1>"),
        ("toneMarkBoundary", "(\u{341}T)\\b", "<$1>"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("ci", [.regularExpression, .caseInsensitive]),
        ("anchoredCI", [.regularExpression, .anchored, .caseInsensitive]),
    ]
    for (optionName, option) in options {
        for lower in lowers {
            for (name, pattern, template) in cases {
                let result = slice.replacingOccurrences(
                    of: pattern, with: template, options: option, range: at(lower)..<at(14))
                // UTF-16 units, so that canonically equivalent results stay apart.
                r.record("\(optionName) from\(lower) \(name)", result.utf16.map { Int($0) })
            }
        }
    }
}
