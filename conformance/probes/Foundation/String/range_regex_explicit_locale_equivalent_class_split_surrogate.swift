// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_explicit_locale_equivalent_class_split_surrogate(_ r: Recorder) {
    // lowerSplit UTF-16: U+10400 3-4, U+0301 5, q 6. The range starts on the trailing surrogate.
    // upperSplit UTF-16: x 3, U+0301 4, q 5, U+10400 6-7. The range ends between the surrogates.
    let subjects: [(String, String, Int, Int)] = [
        ("lowerSplit", "zz-\u{10400}\u{301}q--", 4, 7),
        ("upperSplit", "zz-x\u{301}q\u{10400}--", 4, 7),
    ]
    let locale = Locale(identifier: "en_US")
    func search(_ name: String, _ subject: (String, String, Int, Int), _ pattern: String, ignoringCase: Bool) {
        let base = subject.1
        let slice = base.dropFirst(2)
        let lower = base.utf16.index(base.startIndex, offsetBy: subject.2)
        let upper = base.utf16.index(base.startIndex, offsetBy: subject.3)
        var options: String.CompareOptions = [.regularExpression]
        if ignoringCase { options.insert(.caseInsensitive) }
        for (anchoring, option) in [("unanchored", options), ("anchored", options.union(.anchored))] {
            let found = slice.range(of: pattern, options: option, range: lower..<upper, locale: locale)
            let offsets = found.map {
                [$0.lowerBound.utf16Offset(in: base), $0.upperBound.utf16Offset(in: base)]
            }
            r.record("\(subject.0) \(name) \(anchoring)", offsets)
        }
    }
    // The two spellings of each class are equal as Swift strings. An extra member absent from
    // the subjects gives each subject, order and case setting its own strings.
    let members = ["R", "S", "T", "U", "V", "W", "Y", "B"]
    var next = 0
    for subject in subjects {
        for (setting, ignoringCase) in [("sensitive", false), ("insensitive", true)] {
            let first = members[next]
            let second = members[next + 1]
            next += 2
            let decomposedA = "[a-e\u{301}\(first)]"
            let precomposedA = "[a-\u{E9}\(first)]"
            search("\(setting) decomposedFirst decomposed", subject, decomposedA, ignoringCase: ignoringCase)
            search("\(setting) decomposedFirst precomposed", subject, precomposedA, ignoringCase: ignoringCase)
            search("\(setting) decomposedFirst decomposedAgain", subject, decomposedA, ignoringCase: ignoringCase)
            let decomposedB = "[a-e\u{301}\(second)]"
            let precomposedB = "[a-\u{E9}\(second)]"
            search("\(setting) precomposedFirst precomposed", subject, precomposedB, ignoringCase: ignoringCase)
            search("\(setting) precomposedFirst decomposed", subject, decomposedB, ignoringCase: ignoringCase)
        }
    }
}
