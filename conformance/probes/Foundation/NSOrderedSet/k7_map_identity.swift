// SPDX-License-Identifier: Apache-2.0
// K: whether s.map { $0 } builds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k7_map_identity(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        _ = s.map { $0 }
    }
    _ = f
    r.record("compiled", true)
}
