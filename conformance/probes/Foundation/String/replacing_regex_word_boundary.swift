// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_word_boundary(_ r: Recorder) {
    r.record("start", "ab, cd-ef".replacingOccurrences(of: "\\b[a-z]", with: "*", options: .regularExpression))
    r.record("end", "ab, cd-ef".replacingOccurrences(of: "[a-z]\\b", with: "*", options: .regularExpression))
    r.record("nonASCII", "été x".replacingOccurrences(of: "\\b", with: "|", options: .regularExpression))
    r.record("apostrophe", "it's".replacingOccurrences(of: "\\b", with: "|", options: .regularExpression))
}
