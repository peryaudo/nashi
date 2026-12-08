// SPDX-License-Identifier: Apache-2.0
// Q4: whether hash of the empty set equals that of {a}.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q4_hash_empty_vs_one(_ r: Recorder) {
    r.record("equal", NSSet().hash == sset(["a"]).hash)
}
