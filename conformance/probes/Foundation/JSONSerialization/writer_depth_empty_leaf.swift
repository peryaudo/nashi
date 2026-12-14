// SPDX-License-Identifier: Apache-2.0
// An empty innermost array contributes one container and no scalar leaf.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_writer_depth_empty_leaf(_ r: Recorder) {
    var array = NSMutableArray()
    for depth in 2...513 {
        let outer = NSMutableArray()
        outer.add(array)
        array = outer
        if depth >= 511 {
            r.record("valid\(depth)", JSONSerialization.isValidJSONObject(array))
        }
    }
}
