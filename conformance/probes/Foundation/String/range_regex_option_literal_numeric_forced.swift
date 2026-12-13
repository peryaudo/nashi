// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_option_literal_numeric_forced(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let options: [(String, String.CompareOptions)] = [
        ("regex", [.regularExpression]),
        ("literal", [.regularExpression, .literal]),
        ("numeric", [.regularExpression, .numeric]),
        ("forcedOrdering", [.regularExpression, .forcedOrdering]),
    ]
    let cases: [(String, String, String)] = [
        ("plusSign", "x a+ aa", "a+"),
        ("otherCase", "A a", "a"),
        ("canonical", "e\u{301} \u{E9}", "\u{E9}"),
        ("fullwidth", "\u{FF41} a", "a"),
        ("leadingZeros", "07 7", "7"),
    ]
    for (optionName, option) in options {
        for (name, text, pattern) in cases {
            r.record("\(optionName) \(name)", off(text.range(of: pattern, options: option), text))
        }
    }
}
