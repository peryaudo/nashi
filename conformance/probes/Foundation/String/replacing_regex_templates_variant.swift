// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_templates_variant(_ r: Recorder) {
    r.record("swap", "k=v".replacingOccurrences(of: "(\\w+)=(\\w+)", with: "$2=$1", options: .regularExpression))
    r.record("wholeMatch", "cat dog".replacingOccurrences(of: "[a-z]+", with: "<$0>", options: .regularExpression))
    r.record("wordStart", "one two three".replacingOccurrences(of: "\\b[a-z]", with: "#", options: .regularExpression))
    r.record("escapedDollar", "a1".replacingOccurrences(of: "a(\\d)", with: "\\$$1", options: .regularExpression))
}
