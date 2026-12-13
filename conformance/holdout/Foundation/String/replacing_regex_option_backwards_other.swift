// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_option_backwards_other(_ r: Recorder) {
    // name, text, pattern, template
    let cases: [(String, String, String, String)] = [
        ("overlapping", "ooooooo", "ooo", "Q"),
        ("template", "k=1;m=2;", "([a-z])=([0-9])", "$2:$1"),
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
    r.record("anchoredBothEnds", "no.nono".replacingOccurrences(of: "no", with: "Y", options: anchored))
}
