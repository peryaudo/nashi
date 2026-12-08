// SPDX-License-Identifier: Apache-2.0
// V5: whether u, v, w, x and w, u, x, v have equal hashes.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v5_hash_other_order_other(_ r: Recorder) { r.record("equal", oset(["u", "v", "w", "x"]).hash == oset(["w", "u", "x", "v"]).hash) }
