// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_anchored(_ r: Recorder) {
    r.record("value", "aaa-aaa".replacingOccurrences(of: "a+", with: "X", options: [.regularExpression, .anchored]))
    r.record("noMatchAtStart", "-aaa".replacingOccurrences(of: "a+", with: "X", options: [.regularExpression, .anchored]))
}
