// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_option_numeric(_ r: Recorder) {
    // name, text, pattern, template
    let cases: [(String, String, String, String)] = [
        ("leadingZeros", "7 07 007 \u{FF17}", "7", "X"),
        ("digitRun", "file007 file7", "file7", "X"),
        ("letters", "aa \u{E1} \u{FF41} a+", "a+", "X"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("regex", [.regularExpression]),
        ("option", [.regularExpression, .numeric]),
        ("optionCI", [.regularExpression, .caseInsensitive, .numeric]),
    ]
    for (optionName, option) in options {
        for (name, text, pattern, template) in cases {
            r.record("\(optionName) \(name)", text.replacingOccurrences(of: pattern, with: template, options: option))
        }
    }
}
