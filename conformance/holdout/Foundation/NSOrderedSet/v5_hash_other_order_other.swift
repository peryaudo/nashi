// SPDX-License-Identifier: Apache-2.0
// V5: whether p, q, r and r, q, p have equal hashes.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v5_hash_other_order_other(_ r: Recorder) { r.record("equal", oset(["p", "q", "r"]).hash == oset(["r", "q", "p"]).hash) }
