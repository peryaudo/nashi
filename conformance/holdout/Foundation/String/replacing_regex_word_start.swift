// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_word_start(_ r: Recorder) {
    r.record("value", "alpha beta".replacingOccurrences(of: "\\b[a-z]", with: "*", options: .regularExpression))
}
