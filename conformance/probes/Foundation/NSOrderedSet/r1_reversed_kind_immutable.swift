// SPDX-License-Identifier: Apache-2.0
// R1: whether reversed of an immutable set is mutable.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_r1_reversed_kind_immutable(_ r: Recorder) { r.record("is_mutable", oset(["a", "b"]).reversed.isKind(of: NSMutableOrderedSet.self)) }
