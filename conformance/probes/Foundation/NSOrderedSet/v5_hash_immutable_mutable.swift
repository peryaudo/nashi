// SPDX-License-Identifier: Apache-2.0
// V5: whether a, b immutable and a, b mutable have equal hashes.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_v5_hash_immutable_mutable(_ r: Recorder) { r.record("equal", oset(["a", "b"]).hash == mset(["a", "b"]).hash) }
