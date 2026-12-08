// SPDX-License-Identifier: Apache-2.0
// K: whether an NSIndexSet passes to removeObjects(at:) through `as IndexSet`.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k8_nsindexset_as_cast(_ r: Recorder) {
    let f: () -> Void = {
        let m = NSMutableOrderedSet()
        let n = NSIndexSet(index: 0)
        m.removeObjects(at: n as IndexSet)
    }
    _ = f
    r.record("compiled", true)
}
