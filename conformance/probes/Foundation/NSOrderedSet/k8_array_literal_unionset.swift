// SPDX-License-Identifier: Apache-2.0
// K: whether an array literal passes to unionSet(_:).
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k8_array_literal_unionset(_ r: Recorder) {
    let f: () -> Void = {
        let m = NSMutableOrderedSet()
        m.unionSet(["a", "b"])
    }
    _ = f
    r.record("compiled", true)
}
