// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_template_swap(_ r: Recorder) {
    r.record("value", "user@host".replacingOccurrences(of: "(\\w+)@(\\w+)", with: "$2 at $1", options: .regularExpression))
}
