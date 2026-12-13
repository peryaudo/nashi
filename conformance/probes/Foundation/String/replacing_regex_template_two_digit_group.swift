// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_template_two_digit_group(_ r: Recorder) {
    r.record("value", "a".replacingOccurrences(of: "(a)", with: "$10", options: .regularExpression))
}
