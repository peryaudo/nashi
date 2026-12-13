// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_set_intersection_split_lookahead_other(_ r: Recorder) {
    do {
        // UTF-16: letter 3, supplementary scalar 4-5. Upper bound 5 is between its surrogates.
        let base = "zz-k\u{10410}--"
        let slice = base.dropFirst(2)
        func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
        let locale = Locale(identifier: "en_US")
        let set = "[\\p{L}&&[K]]"
        let patterns: [(String, String)] = [
            ("alone", set),
            ("aheadScalar", set + "(?=\\x{10410})"),
            ("aheadOtherCase", set + "(?=\\x{10438})"),
            ("aheadSurrogate", set + "(?=\\p{Cs})"),
            ("notAheadScalar", set + "(?!\\x{10410})"),
            ("aheadEnd", set + "$"),
        ]
        let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
        for upper in [4, 5, 6] {
            for (name, pattern) in patterns {
                let found = slice.range(of: pattern, options: options, range: at(3)..<at(upper), locale: locale)
                let offsets = found.map {
                    [$0.lowerBound.utf16Offset(in: base), $0.upperBound.utf16Offset(in: base)]
                }
                r.record("en_US to\(upper) \(name)", offsets)
            }
        }
    }
    do {
        // UTF-16: letter 3, supplementary scalar 4-5. Upper bound 5 is between its surrogates.
        let base = "zz-k\u{10410}--"
        let slice = base.dropFirst(2)
        func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
        let locale = Locale(identifier: "tr_TR")
        let set = "[\\p{L}&&[K]]"
        let patterns: [(String, String)] = [
            ("alone", set),
            ("aheadScalar", set + "(?=\\x{10410})"),
            ("aheadOtherCase", set + "(?=\\x{10438})"),
            ("aheadSurrogate", set + "(?=\\p{Cs})"),
            ("notAheadScalar", set + "(?!\\x{10410})"),
            ("aheadEnd", set + "$"),
        ]
        let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
        for upper in [4, 5, 6] {
            for (name, pattern) in patterns {
                let found = slice.range(of: pattern, options: options, range: at(3)..<at(upper), locale: locale)
                let offsets = found.map {
                    [$0.lowerBound.utf16Offset(in: base), $0.upperBound.utf16Offset(in: base)]
                }
                r.record("tr_TR to\(upper) \(name)", offsets)
            }
        }
    }
}
