// SPDX-License-Identifier: Apache-2.0
// K3: whether NSMutableOrderedSet(orderedSet: NSOrderedSet()) builds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k3_mutable_init_orderedset(_ r: Recorder) {
    let m = NSMutableOrderedSet(orderedSet: NSOrderedSet())
    _ = m
    r.record("compiled", true)
}
