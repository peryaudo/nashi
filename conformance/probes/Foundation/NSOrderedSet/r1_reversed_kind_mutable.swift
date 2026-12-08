// SPDX-License-Identifier: Apache-2.0
// R1: whether reversed of a mutable set is mutable.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_r1_reversed_kind_mutable(_ r: Recorder) { r.record("is_mutable", mset(["a", "b"]).reversed.isKind(of: NSMutableOrderedSet.self)) }
