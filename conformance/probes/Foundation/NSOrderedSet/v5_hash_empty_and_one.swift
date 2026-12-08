// SPDX-License-Identifier: Apache-2.0
// V5: whether the empty set and a have equal hashes.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v5_hash_empty_and_one(_ r: Recorder) { r.record("equal", NSOrderedSet().hash == oset(["a"]).hash) }
