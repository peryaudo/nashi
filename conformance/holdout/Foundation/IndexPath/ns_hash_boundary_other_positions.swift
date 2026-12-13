// SPDX-License-Identifier: Apache-2.0
// hash with boundary indexes at other positions of a length-4 path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_boundary_other_positions(_ r: Recorder) {
    r.record("p", (0..<4).map { p -> Int in
        var a = [0, 0, 0, 0]; a[p] = 8192
        return NSIndexPath(indexes: a, length: 4).hash
    })
}
