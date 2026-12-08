// SPDX-License-Identifier: Apache-2.0
// K: whether an array literal passes to removeObjects(at:).
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k8_array_literal_indexset(_ r: Recorder) {
    let f: () -> Void = {
        let m = NSMutableOrderedSet()
        m.removeObjects(at: [0, 1])
    }
    _ = f
    r.record("compiled", true)
}
