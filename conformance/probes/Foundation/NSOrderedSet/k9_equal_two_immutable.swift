// SPDX-License-Identifier: Apache-2.0
// K: whether == builds for two NSOrderedSet.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k9_equal_two_immutable(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        let t = NSOrderedSet()
        _ = s == t
    }
    _ = f
    r.record("compiled", true)
}
