// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_equivalent_lookbehind_inside_grapheme(_ r: Recorder) {
    // UTF-16: x 3, U+0301 4, U+0323 5, q 6, d 7. Every search starts at a mark, inside
    // x's grapheme. Every pattern has a variable-length lookbehind.
    let acuteFirst = "zz-x\u{301}\u{323}qd--"
    let dotFirst = "zz-x\u{323}\u{301}qd--"
    func search(_ name: String, _ base: String, _ pattern: String, upTo end: Int, ignoringCase: Bool) {
        let slice = base.dropFirst(2)
        let lower = base.utf16.index(base.startIndex, offsetBy: 4)
        let upper = base.utf16.index(base.startIndex, offsetBy: end)
        var options: String.CompareOptions = [.regularExpression]
        if ignoringCase { options.insert(.caseInsensitive) }
        for (anchoring, option) in [("unanchored", options), ("anchored", options.union(.anchored))] {
            let found = slice.range(of: pattern, options: option, range: lower..<upper, locale: nil)
            let offsets = found.map {
                [$0.lowerBound.utf16Offset(in: base), $0.upperBound.utf16Offset(in: base)]
            }
            r.record("\(name) \(anchoring)", offsets)
        }
    }
    // Each pair of spellings is equal as Swift strings. The extra member or branch (J, K,
    // M or N, absent from both subjects) gives each order and case setting its own strings.
    // setting, ignoring case, tag when decomposed goes first, tag when precomposed goes first
    let settings: [(String, Bool, String, String)] = [
        ("sensitive", false, "J", "K"),
        ("insensitive", true, "M", "N"),
    ]
    // The upper bound is after d, or between the two marks.
    for (bound, end) in [("toEnd", 8), ("betweenMarks", 5)] {
        for (setting, ignoringCase, decomposedTag, precomposedTag) in settings {
            // A different tag per upper bound keeps the two passes apart.
            let extra = end == 8 ? "" : "Z"
            for (order, tag) in [("decomposedFirst", decomposedTag), ("precomposedFirst", precomposedTag)] {
                // Class range ending in e plus U+0301, or in precomposed é.
                let decomposed = "(?<=q?x)[a-e\u{301}\(tag)\(extra)]"
                let precomposed = "(?<=q?x)[a-\u{E9}\(tag)\(extra)]"
                // The two orders of two combining marks.
                let acuteDot = "(?<=q?x)(?:\u{301}\u{323}|\(tag)\(extra))"
                let dotAcute = "(?<=q?x)(?:\u{323}\u{301}|\(tag)\(extra))"
                let pairs: [(String, String, String)] = order == "decomposedFirst"
                    ? [("class", decomposed, precomposed), ("marks", acuteDot, dotAcute)]
                    : [("class", precomposed, decomposed), ("marks", dotAcute, acuteDot)]
                for (kind, first, second) in pairs {
                    let prefix = "\(bound) \(setting) \(order) \(kind)"
                    // first, second, first again, second again, on both subjects.
                    for (turn, pattern) in [("first", first), ("second", second), ("firstAgain", first), ("secondAgain", second)] {
                        search("\(prefix) \(turn) acuteFirst", acuteFirst, pattern, upTo: end, ignoringCase: ignoringCase)
                        search("\(prefix) \(turn) dotFirst", dotFirst, pattern, upTo: end, ignoringCase: ignoringCase)
                    }
                }
            }
        }
    }
}
