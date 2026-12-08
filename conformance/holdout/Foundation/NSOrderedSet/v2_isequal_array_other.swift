// SPDX-License-Identifier: Apache-2.0
// V2: isEqual(_:) between an NSOrderedSet p, q and an NSArray p, q.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v2_isequal_array_other(_ r: Recorder) { r.record("isEqual", oset(["p", "q"]).isEqual(NSArray(array: ["p", "q"]))) }
