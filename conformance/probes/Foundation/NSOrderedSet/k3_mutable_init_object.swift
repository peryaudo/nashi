// SPDX-License-Identifier: Apache-2.0
// K3: whether NSMutableOrderedSet(object: "a") builds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k3_mutable_init_object(_ r: Recorder) {
    let m = NSMutableOrderedSet(object: "a")
    _ = m
    r.record("compiled", true)
}
