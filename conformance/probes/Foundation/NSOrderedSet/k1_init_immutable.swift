// SPDX-License-Identifier: Apache-2.0
// K1: whether NSOrderedSet() builds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k1_init_immutable(_ r: Recorder) {
    let s = NSOrderedSet()
    _ = s
    r.record("compiled", true)
}
