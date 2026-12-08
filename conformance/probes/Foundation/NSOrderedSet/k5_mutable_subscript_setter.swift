// SPDX-License-Identifier: Apache-2.0
// K5: whether m[0] = "x" builds for NSMutableOrderedSet.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k5_mutable_subscript_setter(_ r: Recorder) {
    let m = NSMutableOrderedSet()
    m.add("a")
    let f: () -> Void = { m[0] = "x" }
    _ = f
    r.record("compiled", true)
}
