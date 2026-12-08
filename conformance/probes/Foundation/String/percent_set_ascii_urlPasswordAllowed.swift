// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_set_ascii_urlPasswordAllowed(_ r: Recorder) {
    var unchanged: [Int] = []
    for v in 0x20...0x7E {
        let c = String(Unicode.Scalar(UInt8(v)))
        if c.addingPercentEncoding(withAllowedCharacters: .urlPasswordAllowed) == c { unchanged.append(v) }
    }
    r.record("allowed", unchanged)
}
