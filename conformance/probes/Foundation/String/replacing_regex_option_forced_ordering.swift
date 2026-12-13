// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_option_forced_ordering(_ r: Recorder) {
    // name, text, pattern, template
    let cases: [(String, String, String, String)] = [
        ("otherCase", "aa A a+", "a+", "X"),
        ("canonical", "e\u{301} \u{E9}", "\u{E9}", "X"),
        ("fullwidth", "a \u{FF41}", "a", "X"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("regex", [.regularExpression]),
        ("option", [.regularExpression, .forcedOrdering]),
        ("optionCI", [.regularExpression, .caseInsensitive, .forcedOrdering]),
    ]
    for (optionName, option) in options {
        for (name, text, pattern, template) in cases {
            r.record("\(optionName) \(name)", text.replacingOccurrences(of: pattern, with: template, options: option))
        }
    }
}
