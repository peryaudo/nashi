// SPDX-License-Identifier: Apache-2.0
// Q4: whether hash of {a} equals hash of {b}.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q4_hash_other_member(_ r: Recorder) {
    r.record("equal", sset(["a"]).hash == sset(["b"]).hash)
}
