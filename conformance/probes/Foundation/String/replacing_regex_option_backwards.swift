// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_option_backwards(_ r: Recorder) {
    // name, text, pattern, template
    let cases: [(String, String, String, String)] = [
        ("overlapping", "aaaaa", "aa", "X"),
        ("template", "a1 b2 c3", "([a-z])([0-9])", "$2$1"),
        ("emptyMatch", "abc", "x*", "-"),
        ("accentedFullwidth", "\u{E1} \u{FF41} a\u{301}", "\u{E1}|\u{FF41}", "<$0>"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("regex", [.regularExpression]),
        ("option", [.regularExpression, .backwards]),
        ("optionCI", [.regularExpression, .caseInsensitive, .backwards]),
    ]
    for (optionName, option) in options {
        for (name, text, pattern, template) in cases {
            r.record("\(optionName) \(name)", text.replacingOccurrences(of: pattern, with: template, options: option))
        }
    }
    let anchored: String.CompareOptions = [.regularExpression, .anchored, .backwards]
    r.record("anchoredBothEnds", "ab-abab".replacingOccurrences(of: "ab", with: "X", options: anchored))
    r.record("anchoredStartOnly", "abab-".replacingOccurrences(of: "ab", with: "X", options: anchored))
}
