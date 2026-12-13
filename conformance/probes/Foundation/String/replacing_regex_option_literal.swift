// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_option_literal(_ r: Recorder) {
    // name, text, pattern, template
    let cases: [(String, String, String, String)] = [
        ("plusSign", "aa a+ A+", "a+", "X"),
        ("template", "aa a+", "(a)\\+", "$1$1"),
        ("canonical", "e\u{301} \u{E9}", "\u{E9}", "X"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("regex", [.regularExpression]),
        ("option", [.regularExpression, .literal]),
        ("optionCI", [.regularExpression, .caseInsensitive, .literal]),
    ]
    for (optionName, option) in options {
        for (name, text, pattern, template) in cases {
            r.record("\(optionName) \(name)", text.replacingOccurrences(of: pattern, with: template, options: option))
        }
    }
}
