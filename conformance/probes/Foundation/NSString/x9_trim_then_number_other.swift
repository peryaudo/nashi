// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x9_trim_then_number_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("\t\r\n-7\n")
    r.record("trimmed", ns(s.trimmingCharacters(in: .whitespacesAndNewlines)).integerValue)
    r.record("untrimmed", s.integerValue)
}
