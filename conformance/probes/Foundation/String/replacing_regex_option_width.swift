// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_option_width(_ r: Recorder) {
    // name, text, pattern, template
    let cases: [(String, String, String, String)] = [
        ("asciiOnFullwidth", "aa \u{FF41} \u{FF21} a", "a+", "X"),
        ("fullwidthOnAscii", "a \u{FF41} A", "\u{FF41}", "X"),
        ("digits", "12 \u{FF11}\u{FF12}", "1(2)", "<$1>"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("regex", [.regularExpression]),
        ("option", [.regularExpression, .widthInsensitive]),
        ("optionCI", [.regularExpression, .caseInsensitive, .widthInsensitive]),
    ]
    for (optionName, option) in options {
        for (name, text, pattern, template) in cases {
            r.record("\(optionName) \(name)", text.replacingOccurrences(of: pattern, with: template, options: option))
        }
    }
}
