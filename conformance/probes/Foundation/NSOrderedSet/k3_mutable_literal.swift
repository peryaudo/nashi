// SPDX-License-Identifier: Apache-2.0
// K3: whether `let m: NSMutableOrderedSet = ["a", "b"]` builds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k3_mutable_literal(_ r: Recorder) {
    let m: NSMutableOrderedSet = ["a", "b"]
    _ = m
    r.record("compiled", true)
}
