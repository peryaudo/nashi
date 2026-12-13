// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_template_backslash_dollar(_ r: Recorder) {
    r.record("value", "a".replacingOccurrences(of: "(a)", with: "\\$1", options: .regularExpression))
}
