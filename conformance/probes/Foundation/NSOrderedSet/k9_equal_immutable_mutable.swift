// SPDX-License-Identifier: Apache-2.0
// K: whether == builds for an NSOrderedSet and an NSMutableOrderedSet.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k9_equal_immutable_mutable(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        let t = NSMutableOrderedSet()
        _ = s == t
    }
    _ = f
    r.record("compiled", true)
}
