// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_case_insensitive(_ r: Recorder) {
    r.record("value", "Tag TAG tag".replacingOccurrences(of: "t[a-z]g", with: "x", options: [.regularExpression, .caseInsensitive]))
}
