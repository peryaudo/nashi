// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_set_high_urlFragmentAllowed(_ r: Recorder) {
    var unchanged: [Int] = []
    for v in 0x80...0xFF {
        let c = String(Unicode.Scalar(UInt8(v)))
        if c.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) == c { unchanged.append(v) }
    }
    for v in [0x3042, 0x20AC, 0x1F600] {
        let c = String(Unicode.Scalar(UInt32(v))!)
        if c.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) == c { unchanged.append(v) }
    }
    r.record("allowed", unchanged)
}
