// SPDX-License-Identifier: Apache-2.0
// K1: whether NSMutableOrderedSet() builds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k1_init_mutable(_ r: Recorder) {
    let s = NSMutableOrderedSet()
    _ = s
    r.record("compiled", true)
}
