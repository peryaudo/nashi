// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x9_trim_then_number(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("\n 42 \n")
    r.record("trimmed", ns(s.trimmingCharacters(in: .whitespacesAndNewlines)).integerValue)
    r.record("untrimmed", s.integerValue)
}
