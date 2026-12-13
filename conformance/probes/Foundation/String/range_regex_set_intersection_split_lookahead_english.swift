// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_set_intersection_split_lookahead_english(_ r: Recorder) {
    // UTF-16: letter 3, supplementary scalar 4-5. Upper bound 5 is between its surrogates.
    let base = "zz-i\u{10400}--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    let locale = Locale(identifier: "en_US")
    let set = "[\\p{L}&&[I]]"
    let patterns: [(String, String)] = [
        ("alone", set),
        ("aheadScalar", set + "(?=\\x{10400})"),
        ("aheadOtherCase", set + "(?=\\x{10428})"),
        ("aheadSurrogate", set + "(?=\\p{Cs})"),
        ("notAheadScalar", set + "(?!\\x{10400})"),
        ("aheadEnd", set + "$"),
    ]
    let options: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
    for upper in [4, 5, 6] {
        for (name, pattern) in patterns {
            let found = slice.range(of: pattern, options: options, range: at(3)..<at(upper), locale: locale)
            let offsets = found.map {
                [$0.lowerBound.utf16Offset(in: base), $0.upperBound.utf16Offset(in: base)]
            }
            r.record("to\(upper) \(name)", offsets)
        }
    }
}
