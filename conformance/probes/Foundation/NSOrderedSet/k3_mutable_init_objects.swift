// SPDX-License-Identifier: Apache-2.0
// K3: whether NSMutableOrderedSet(objects: "a", "b") builds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k3_mutable_init_objects(_ r: Recorder) {
    let m = NSMutableOrderedSet(objects: "a", "b")
    _ = m
    r.record("compiled", true)
}
