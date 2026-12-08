// SPDX-License-Identifier: Apache-2.0
// B10: whether the hashes of a bridged Swift set and of an equal NSSet are equal.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b10_hash_bridged_native(_ r: Recorder) {
    let v: Set<String> = ["a", "b"]
    r.record("equal", (v as NSSet).hash == sset(["a", "b"]).hash)
}
