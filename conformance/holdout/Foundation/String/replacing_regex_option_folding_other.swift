// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_option_folding_other(_ r: Recorder) {
    // name, text, pattern, template
    let cases: [(String, String, String, String)] = [
        ("asciiOnFullwidth", "no \u{FF4E}\u{FF4F}", "no", "Y"),
        ("fullwidthOnAscii", "no \u{FF4E}\u{FF4F}", "\u{FF4E}\u{FF4F}", "Y"),
    ]
    let options: [(String, String.CompareOptions)] = [
        ("regex", [.regularExpression]),
        ("option", [.regularExpression, .widthInsensitive]),
        ("optionCI", [.regularExpression, .caseInsensitive, .widthInsensitive]),
    ]
    r.record("diacriticPlain", "o \u{F6} o\u{308}".replacingOccurrences(of: "o", with: "Y", options: [.regularExpression, .diacriticInsensitive]))
    r.record("diacriticAccented", "o \u{F6} o\u{308}".replacingOccurrences(of: "\u{F6}", with: "Y", options: [.regularExpression, .diacriticInsensitive]))
    for (optionName, option) in options {
        for (name, text, pattern, template) in cases {
            r.record("\(optionName) \(name)", text.replacingOccurrences(of: pattern, with: template, options: option))
        }
    }
}
