// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_range_dollar(_ r: Recorder) {
    let s = "aab"
    let range = s.startIndex..<s.index(s.startIndex, offsetBy: 2)
    r.record("value", s.replacingOccurrences(of: "a$", with: "X", options: .regularExpression, range: range))
}
