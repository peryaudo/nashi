// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_range_caret(_ r: Recorder) {
    let s = "baa"
    let range = s.index(s.startIndex, offsetBy: 1)..<s.endIndex
    r.record("value", s.replacingOccurrences(of: "^a", with: "X", options: .regularExpression, range: range))
}
