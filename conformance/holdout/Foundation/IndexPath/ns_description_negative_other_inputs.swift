// SPDX-License-Identifier: Apache-2.0
// description of signed indexes, other inputs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_description_negative_other_inputs(_ r: Recorder) {
    let o = NSIndexPath(indexes: [3, -20000, 0], length: 3)
    let s = o.description
    let tail = s.firstIndex(of: "{").map { String(s[$0...]) }
    r.record("tail", tail)
}
