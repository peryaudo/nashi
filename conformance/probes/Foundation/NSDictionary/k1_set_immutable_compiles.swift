// SPDX-License-Identifier: Apache-2.0
// K1: whether d[k] = v builds on an NSDictionary with k declared any NSCopying (compiled, never run).
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_k1_set_immutable_compiles(_ r: Recorder) {
    let d = NSDictionary()
    let k: any NSCopying = str("a")
    let assign: () -> Void = { d[k] = num(1) }
    _ = assign
    r.record("compiled", true)
    r.record("count", d.count)
}
