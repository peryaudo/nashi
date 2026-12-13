// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_option_diacritic(_ r: Recorder) {
    // name, text, pattern, template
    let cases: [(String, String, String, String)] = [
        ("plainOnAccented", "aa \u{E1} a\u{301} \u{C1}", "a+", "X"),
        ("precomposedPattern", "a \u{E1} a\u{301} \u{C1}", "\u{E1}", "X"),
        ("decomposedPattern", "a \u{E1} a\u{301}", "a\u{301}", "X"),
        ("word", "cafe caf\u{E9} cafe\u{301}", "cafe", "X"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("regex", [.regularExpression]),
        ("option", [.regularExpression, .diacriticInsensitive]),
        ("optionCI", [.regularExpression, .caseInsensitive, .diacriticInsensitive]),
    ]
    for (optionName, option) in options {
        for (name, text, pattern, template) in cases {
            r.record("\(optionName) \(name)", text.replacingOccurrences(of: pattern, with: template, options: option))
        }
    }
}
