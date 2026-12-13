// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_equivalent_class_icu_only_subject(_ r: Recorder) {
    // UTF-16: x 3, U+0301 4. In "bare" nothing but U+0301 can match any class below.
    // In "full", q 5 is inside every range a...é. Every search starts at the mark.
    let bare = "zz-x\u{301}--"
    let full = "zz-x\u{301}qd--"
    func search(_ name: String, _ base: String, _ pattern: String, ignoringCase: Bool) {
        let slice = base.dropFirst(2)
        let lower = base.utf16.index(base.startIndex, offsetBy: 4)
        let upper = base.utf16.index(base.startIndex, offsetBy: 7)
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
    // The two spellings of each class are equal as Swift strings. The extra member (J, K, M
    // or N, absent from both subjects) gives each order and case setting its own strings.
    for (setting, ignoringCase, first, second) in [("sensitive", false, "J", "K"), ("insensitive", true, "M", "N")] {
        // Decomposed first, then the precomposed spelling, then decomposed again.
        let decomposedA = "[a-e\u{301}\(first)]"
        let precomposedA = "[a-\u{E9}\(first)]"
        search("\(setting) decomposedFirst decomposed", bare, decomposedA, ignoringCase: ignoringCase)
        search("\(setting) decomposedFirst control", full, "q", ignoringCase: ignoringCase)
        search("\(setting) decomposedFirst precomposed", bare, precomposedA, ignoringCase: ignoringCase)
        search("\(setting) decomposedFirst precomposedFull", full, precomposedA, ignoringCase: ignoringCase)
        search("\(setting) decomposedFirst decomposedAgain", bare, decomposedA, ignoringCase: ignoringCase)
        // Precomposed first, shown to match q, then the decomposed spelling.
        let decomposedB = "[a-e\u{301}\(second)]"
        let precomposedB = "[a-\u{E9}\(second)]"
        search("\(setting) precomposedFirst precomposedFull", full, precomposedB, ignoringCase: ignoringCase)
        search("\(setting) precomposedFirst control", full, "q", ignoringCase: ignoringCase)
        search("\(setting) precomposedFirst decomposed", bare, decomposedB, ignoringCase: ignoringCase)
    }
}
