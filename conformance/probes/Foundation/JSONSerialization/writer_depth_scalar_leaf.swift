// SPDX-License-Identifier: Apache-2.0
// Writer validity just below the first rejected scalar nesting depth.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_writer_depth_scalar_leaf(_ r: Recorder) {
    var value: Any = NSNumber(value: 0)
    for _ in 1...511 {
        let outer = NSMutableArray()
        outer.add(value)
        value = outer
    }
    r.record("valid", JSONSerialization.isValidJSONObject(value))
}
